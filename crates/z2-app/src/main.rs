//! wgpu presentation for the native port (ROADMAP Phase 6): loads the
//! ROM (SHA256-asserted via z2-nes), steps `z2_core::Core` once per
//! presented frame with keyboard joypad sampled once per frame, and
//! blits the index framebuffer 1:1. Presentation only — simulation
//! correctness is proven headless in z2-core/z2-nes; nothing here may
//! feed back into simulation state. No manual playtest is a gate.

#![forbid(unsafe_code)]

use std::collections::HashSet;
use std::sync::Arc;
use winit::application::ApplicationHandler;
use winit::dpi::LogicalSize;
use winit::error::EventLoopError;
use winit::event::{ElementState, KeyEvent, WindowEvent};
use winit::event_loop::{ActiveEventLoop, EventLoop};
use winit::keyboard::{KeyCode, PhysicalKey};
use winit::window::{Window, WindowId};
use z2_core::{
    Core, Input, BUTTON_A, BUTTON_B, BUTTON_DOWN, BUTTON_LEFT, BUTTON_RIGHT, BUTTON_SELECT,
    BUTTON_START, BUTTON_UP, HEIGHT, WIDTH,
};

/// NES master palette (presentation choice only; framebuffer indices
/// are the proven quantity, RGB values are not a gate).
const NES_PALETTE: [[u8; 3]; 64] = [
    [0x54, 0x54, 0x54],
    [0x00, 0x1E, 0x74],
    [0x00, 0x20, 0xA8],
    [0x44, 0x00, 0x96],
    [0x8A, 0x00, 0xA8],
    [0xA8, 0x00, 0x20],
    [0xA8, 0x10, 0x00],
    [0x88, 0x30, 0x00],
    [0x74, 0x4E, 0x00],
    [0x38, 0x60, 0x00],
    [0x00, 0x68, 0x00],
    [0x00, 0x60, 0x44],
    [0x00, 0x55, 0x66],
    [0x00, 0x00, 0x00],
    [0x00, 0x00, 0x00],
    [0x00, 0x00, 0x00],
    [0x98, 0x98, 0x98],
    [0x0C, 0x54, 0xFF],
    [0x20, 0x69, 0xFF],
    [0x80, 0x00, 0xFF],
    [0xBC, 0x00, 0xFF],
    [0xE0, 0x00, 0x7F],
    [0xE0, 0x4A, 0x00],
    [0xD4, 0x7A, 0x00],
    [0xC4, 0xA2, 0x00],
    [0x64, 0xBC, 0x00],
    [0x00, 0xD4, 0x00],
    [0x00, 0xCE, 0x88],
    [0x00, 0x9E, 0xB4],
    [0x00, 0x00, 0x00],
    [0x00, 0x00, 0x00],
    [0x00, 0x00, 0x00],
    [0xDE, 0xDE, 0xDE],
    [0x76, 0x9E, 0xFF],
    [0x66, 0x9E, 0xFF],
    [0xB2, 0x72, 0xFF],
    [0xE6, 0x64, 0xFF],
    [0xFF, 0x76, 0xFF],
    [0xFF, 0x9E, 0x7F],
    [0xFF, 0xC4, 0x74],
    [0xFF, 0xDC, 0x74],
    [0x9E, 0xEA, 0x00],
    [0x5A, 0xFE, 0x38],
    [0x3E, 0xFE, 0x9E],
    [0x28, 0xEA, 0xCF],
    [0x4A, 0x4A, 0x4A],
    [0x00, 0x00, 0x00],
    [0x00, 0x00, 0x00],
    [0xFF, 0xFF, 0xFF],
    [0xB8, 0xD8, 0xFF],
    [0xC4, 0xD8, 0xFF],
    [0xD8, 0xB8, 0xFF],
    [0xFC, 0xBE, 0xFF],
    [0xFC, 0xC4, 0xFF],
    [0xFC, 0xD8, 0xB8],
    [0xFC, 0xE4, 0xA4],
    [0xFC, 0xE8, 0xB8],
    [0xB0, 0xF8, 0x88],
    [0x88, 0xFC, 0xA4],
    [0x88, 0xFC, 0xCC],
    [0x88, 0xFC, 0xE4],
    [0x00, 0x00, 0x00],
    [0x00, 0x00, 0x00],
    [0x00, 0x00, 0x00],
];

const SHADER: &str = r#"
struct VsOut { @builtin(position) pos: vec4<f32>, @location(0) uv: vec2<f32> }
@vertex fn vs(@builtin(vertex_index) i: u32) -> VsOut {
    var p = array<vec2<f32>, 3>(vec2(-1.0, -1.0), vec2(3.0, -1.0), vec2(-1.0, 3.0));
    var t = array<vec2<f32>, 3>(vec2(0.0, 1.0), vec2(2.0, 1.0), vec2(0.0, -1.0));
    var o: VsOut;
    o.pos = vec4(p[i], 0.0, 1.0);
    o.uv = t[i];
    return o;
}
@group(0) @binding(0) var tex: texture_2d<f32>;
@group(0) @binding(1) var samp: sampler;
@fragment fn fs(i: VsOut) -> @location(0) vec4<f32> {
    return textureSample(tex, samp, i.uv);
}
"#;

struct State {
    surface: wgpu::Surface<'static>,
    device: wgpu::Device,
    queue: wgpu::Queue,
    config: wgpu::SurfaceConfiguration,
    pipeline: wgpu::RenderPipeline,
    bind_group: wgpu::BindGroup,
    texture: wgpu::Texture,
}

impl State {
    fn new(window: Arc<Window>) -> Result<Self, String> {
        let instance = wgpu::Instance::default();
        let surface = instance
            .create_surface(window)
            .map_err(|e| format!("create_surface: {e:?}"))?;
        let adapter = pollster::block_on(instance.request_adapter(&wgpu::RequestAdapterOptions {
            power_preference: wgpu::PowerPreference::HighPerformance,
            force_fallback_adapter: false,
            compatible_surface: Some(&surface),
            apply_limit_buckets: false,
        }))
        .map_err(|e| format!("request_adapter: {e:?}"))?;
        let (device, queue) = pollster::block_on(adapter.request_device(&wgpu::DeviceDescriptor {
            label: Some("z2-device"),
            required_features: wgpu::Features::empty(),
            required_limits: wgpu::Limits::default(),
            default_queue: wgpu::QueueDescriptor { label: None },
            experimental_features: wgpu::ExperimentalFeatures::disabled(),
            memory_hints: wgpu::MemoryHints::default(),
            trace: wgpu::Trace::Off,
        }))
        .map_err(|e| format!("request_device: {e:?}"))?;
        let caps = surface.get_capabilities(&adapter);
        let format = caps
            .formats
            .iter()
            .copied()
            .find(|f| {
                matches!(
                    f,
                    wgpu::TextureFormat::Bgra8UnormSrgb | wgpu::TextureFormat::Rgba8UnormSrgb
                )
            })
            .unwrap_or(caps.formats.first().copied().ok_or("no surface formats")?);
        let config = wgpu::SurfaceConfiguration {
            usage: wgpu::TextureUsages::RENDER_ATTACHMENT,
            format,
            color_space: wgpu::SurfaceColorSpace::Auto,
            width: WIDTH as u32 * 2,
            height: HEIGHT as u32 * 2,
            present_mode: caps
                .present_modes
                .first()
                .copied()
                .unwrap_or(wgpu::PresentMode::Fifo),
            alpha_mode: caps
                .alpha_modes
                .first()
                .copied()
                .unwrap_or(wgpu::CompositeAlphaMode::Auto),
            view_formats: vec![],
            desired_maximum_frame_latency: 2,
        };
        let texture = device.create_texture(&wgpu::TextureDescriptor {
            label: Some("z2-framebuffer"),
            size: wgpu::Extent3d {
                width: WIDTH as u32,
                height: HEIGHT as u32,
                depth_or_array_layers: 1,
            },
            mip_level_count: 1,
            sample_count: 1,
            dimension: wgpu::TextureDimension::D2,
            format: wgpu::TextureFormat::Rgba8UnormSrgb,
            usage: wgpu::TextureUsages::TEXTURE_BINDING | wgpu::TextureUsages::COPY_DST,
            view_formats: &[],
            texture_binding_view_dimension: None,
        });
        let view = texture.create_view(&wgpu::TextureViewDescriptor::default());
        let sampler = device.create_sampler(&wgpu::SamplerDescriptor {
            label: Some("z2-sampler"),
            address_mode_u: wgpu::AddressMode::ClampToEdge,
            address_mode_v: wgpu::AddressMode::ClampToEdge,
            address_mode_w: wgpu::AddressMode::ClampToEdge,
            mag_filter: wgpu::FilterMode::Linear,
            min_filter: wgpu::FilterMode::Linear,
            mipmap_filter: wgpu::MipmapFilterMode::Nearest,
            ..Default::default()
        });
        let layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("z2-layout"),
            entries: &[
                wgpu::BindGroupLayoutEntry {
                    binding: 0,
                    visibility: wgpu::ShaderStages::FRAGMENT,
                    ty: wgpu::BindingType::Texture {
                        sample_type: wgpu::TextureSampleType::Float { filterable: true },
                        view_dimension: wgpu::TextureViewDimension::D2,
                        multisampled: false,
                    },
                    count: None,
                },
                wgpu::BindGroupLayoutEntry {
                    binding: 1,
                    visibility: wgpu::ShaderStages::FRAGMENT,
                    ty: wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering),
                    count: None,
                },
            ],
        });
        let bind_group = device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: Some("z2-bind-group"),
            layout: &layout,
            entries: &[
                wgpu::BindGroupEntry {
                    binding: 0,
                    resource: wgpu::BindingResource::TextureView(&view),
                },
                wgpu::BindGroupEntry {
                    binding: 1,
                    resource: wgpu::BindingResource::Sampler(&sampler),
                },
            ],
        });
        let shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("z2-shader"),
            source: wgpu::ShaderSource::Wgsl(SHADER.into()),
        });
        let pipeline_layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: Some("z2-pipeline-layout"),
            bind_group_layouts: &[Some(&layout)],
            immediate_size: 0,
        });
        let pipeline = device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some("z2-pipeline"),
            layout: Some(&pipeline_layout),
            vertex: wgpu::VertexState {
                module: &shader,
                entry_point: Some("vs"),
                buffers: &[],
                compilation_options: wgpu::PipelineCompilationOptions::default(),
            },
            fragment: Some(wgpu::FragmentState {
                module: &shader,
                entry_point: Some("fs"),
                targets: &[Some(wgpu::ColorTargetState {
                    format,
                    blend: None,
                    write_mask: wgpu::ColorWrites::ALL,
                })],
                compilation_options: wgpu::PipelineCompilationOptions::default(),
            }),
            primitive: wgpu::PrimitiveState::default(),
            depth_stencil: None,
            multisample: wgpu::MultisampleState::default(),
            multiview_mask: None,
            cache: None,
        });
        Ok(Self {
            surface,
            device,
            queue,
            config,
            pipeline,
            bind_group,
            texture,
        })
    }

    fn render(&mut self, core: &z2_core::Framebuffer) {
        // Index -> RGBA upload (presentation only).
        let mut rgba = vec![0u8; WIDTH * HEIGHT * 4];
        for y in 0..HEIGHT {
            for x in 0..WIDTH {
                let idx = core.get(x, y).unwrap_or(0) as usize & 0x3F;
                let c = NES_PALETTE[idx];
                let o = (y * WIDTH + x) * 4;
                rgba[o] = c[0];
                rgba[o + 1] = c[1];
                rgba[o + 2] = c[2];
                rgba[o + 3] = 0xFF;
            }
        }
        self.queue.write_texture(
            wgpu::TexelCopyTextureInfo {
                texture: &self.texture,
                mip_level: 0,
                origin: wgpu::Origin3d::ZERO,
                aspect: wgpu::TextureAspect::All,
            },
            &rgba,
            wgpu::TexelCopyBufferLayout {
                offset: 0,
                bytes_per_row: Some((WIDTH * 4) as u32),
                rows_per_image: Some(HEIGHT as u32),
            },
            wgpu::Extent3d {
                width: WIDTH as u32,
                height: HEIGHT as u32,
                depth_or_array_layers: 1,
            },
        );
        let frame = match self.surface.get_current_texture() {
            wgpu::CurrentSurfaceTexture::Success(f)
            | wgpu::CurrentSurfaceTexture::Suboptimal(f) => f,
            wgpu::CurrentSurfaceTexture::Outdated => {
                self.surface.configure(&self.device, &self.config);
                return;
            }
            _ => return,
        };
        let view = frame
            .texture
            .create_view(&wgpu::TextureViewDescriptor::default());
        let mut encoder = self
            .device
            .create_command_encoder(&wgpu::CommandEncoderDescriptor {
                label: Some("z2-frame"),
            });
        {
            let mut pass = encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                label: Some("z2-clear"),
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &view,
                    resolve_target: None,
                    depth_slice: None,
                    ops: wgpu::Operations {
                        load: wgpu::LoadOp::Clear(wgpu::Color {
                            r: 0.0,
                            g: 0.0,
                            b: 0.0,
                            a: 1.0,
                        }),
                        store: wgpu::StoreOp::Store,
                    },
                })],
                depth_stencil_attachment: None,
                timestamp_writes: None,
                occlusion_query_set: None,
                multiview_mask: None,
            });
            pass.set_pipeline(&self.pipeline);
            pass.set_bind_group(0, &self.bind_group, &[]);
            pass.draw(0..3, 0..1);
        }
        self.queue.submit(std::iter::once(encoder.finish()));
        self.queue.present(frame);
    }
}

fn load_core() -> Result<Core, String> {
    let path = std::env::args()
        .nth(1)
        .or_else(|| std::env::var("Z2_ROM").ok())
        .ok_or_else(|| "usage: z2-app <rom.nes> (or set Z2_ROM)".to_string())?;
    let bytes = std::fs::read(&path).map_err(|e| format!("read {path}: {e}"))?;
    let rom = z2_nes::rom::Rom::parse(&bytes).map_err(|e| format!("parse ROM: {e}"))?;
    rom.verify_expected_hash()
        .map_err(|e| format!("ROM hash mismatch: {e}"))?;
    Ok(Core::new(rom.prg().to_vec(), rom.chr().to_vec()))
}

fn joypad(keys: &HashSet<KeyCode>) -> Input {
    let mut bits = 0u8;
    let has = |c: &KeyCode| keys.contains(c);
    if has(&KeyCode::ArrowUp) || has(&KeyCode::KeyW) {
        bits |= BUTTON_UP;
    }
    if has(&KeyCode::ArrowDown) || has(&KeyCode::KeyS) {
        bits |= BUTTON_DOWN;
    }
    if has(&KeyCode::ArrowLeft) || has(&KeyCode::KeyA) {
        bits |= BUTTON_LEFT;
    }
    if has(&KeyCode::ArrowRight) || has(&KeyCode::KeyD) {
        bits |= BUTTON_RIGHT;
    }
    if has(&KeyCode::KeyX) {
        bits |= BUTTON_A;
    }
    if has(&KeyCode::KeyZ) {
        bits |= BUTTON_B;
    }
    if has(&KeyCode::Enter) {
        bits |= BUTTON_START;
    }
    if has(&KeyCode::ShiftLeft) || has(&KeyCode::ShiftRight) {
        bits |= BUTTON_SELECT;
    }
    Input::from_bits(bits)
}

struct App {
    state: Option<State>,
    window: Option<Arc<Window>>,
    core: Option<Core>,
    keys: HashSet<KeyCode>,
    /// Presentation-side fixed-step accumulator (60 Hz sim steps
    /// per wall-clock second, capped per redraw). Chooses how many
    /// deterministic core steps to run; the simulation itself has
    /// no clock and stays golden-provable headless.
    last_step: std::time::Instant,
    carry: std::time::Duration,
}

impl ApplicationHandler for App {
    fn resumed(&mut self, event_loop: &ActiveEventLoop) {
        let attrs = Window::default_attributes()
            .with_title("Zelda II — decomp port")
            .with_inner_size(LogicalSize::new(WIDTH as f64 * 2.0, HEIGHT as f64 * 2.0));
        match event_loop.create_window(attrs) {
            Ok(window) => {
                let window = Arc::new(window);
                match State::new(window.clone()) {
                    Ok(mut state) => {
                        let size = window.inner_size();
                        state.config.width = size.width.max(1);
                        state.config.height = size.height.max(1);
                        state.surface.configure(&state.device, &state.config);
                        self.state = Some(state);
                        self.window = Some(window);
                    }
                    Err(e) => {
                        eprintln!("z2-app: wgpu init failed: {e}");
                        event_loop.exit();
                    }
                }
            }
            Err(e) => {
                eprintln!("z2-app: create_window failed: {e}");
                event_loop.exit();
            }
        }
    }

    fn window_event(&mut self, event_loop: &ActiveEventLoop, _id: WindowId, event: WindowEvent) {
        match event {
            WindowEvent::CloseRequested => event_loop.exit(),
            WindowEvent::KeyboardInput {
                event:
                    KeyEvent {
                        physical_key: PhysicalKey::Code(code),
                        state: key_state,
                        ..
                    },
                ..
            } => {
                if code == KeyCode::Escape && key_state == ElementState::Pressed {
                    event_loop.exit();
                    return;
                }
                match key_state {
                    ElementState::Pressed => {
                        self.keys.insert(code);
                    }
                    ElementState::Released => {
                        self.keys.remove(&code);
                    }
                }
            }
            WindowEvent::Resized(size) => {
                if let Some(state) = &mut self.state {
                    state.config.width = size.width.max(1);
                    state.config.height = size.height.max(1);
                    state.surface.configure(&state.device, &state.config);
                }
            }
            WindowEvent::RedrawRequested => {
                if let (Some(state), Some(core)) = (&mut self.state, &mut self.core) {
                    let input = joypad(&self.keys);
                    let now = std::time::Instant::now();
                    self.carry += now.duration_since(self.last_step);
                    self.last_step = now;
                    const STEP: std::time::Duration =
                        std::time::Duration::from_micros(1_000_000 / 60);
                    let mut steps = 0u32;
                    while self.carry >= STEP && steps < 5 {
                        self.carry -= STEP;
                        steps += 1;
                    }
                    if steps == 5 {
                        self.carry = std::time::Duration::ZERO;
                    }
                    if steps == 0 {
                        steps = 1;
                    }
                    let mut fb = z2_core::Framebuffer::new(0);
                    for _ in 0..steps {
                        fb = core.step_frame(input).clone();
                    }
                    state.render(&fb);
                }
                if let Some(window) = &self.window {
                    window.request_redraw();
                }
            }
            _ => {}
        }
    }
}

fn run() -> Result<(), EventLoopError> {
    let core = match load_core() {
        Ok(c) => c,
        Err(e) => {
            eprintln!("z2-app: {e}");
            std::process::exit(1);
        }
    };
    let event_loop = EventLoop::new()?;
    let mut app = App {
        state: None,
        window: None,
        core: Some(core),
        keys: HashSet::new(),
        last_step: std::time::Instant::now(),
        carry: std::time::Duration::ZERO,
    };
    event_loop.run_app(&mut app)
}

fn main() {
    if let Err(e) = run() {
        eprintln!("z2-app: {e}");
        std::process::exit(1);
    }
}
