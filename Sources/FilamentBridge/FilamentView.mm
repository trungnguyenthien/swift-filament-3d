#import "FilamentView.h"
#import <QuartzCore/CAMetalLayer.h>
#import <Metal/Metal.h>

// Filament public C++ headers
#include <filament/Engine.h>
#include <filament/Renderer.h>
#include <filament/Scene.h>
#include <filament/View.h>
#include <filament/Camera.h>
#include <filament/Viewport.h>
#include <utils/EntityManager.h>

@implementation FilamentView {
    filament::Engine* _engine;
    filament::SwapChain* _swapChain;
    filament::Renderer* _renderer;
    filament::Scene* _scene;
    filament::View* _view;
    filament::Camera* _camera;
    
    utils::Entity _cameraEntity;
    CADisplayLink* _displayLink;
    
    float _clearColor[4];
}

+ (Class)layerClass {
    return [CAMetalLayer class];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupFilament];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self setupFilament];
    }
    return self;
}

- (void)setupFilament {
    // 1. Configure the CALayer as CAMetalLayer
    CAMetalLayer* metalLayer = (CAMetalLayer*)self.layer;
    metalLayer.pixelFormat = MTLPixelFormatBGRA8Unorm;
    metalLayer.device = MTLCreateSystemDefaultDevice();
    
    // 2. Create the Filament Engine with Metal Backend
    _engine = filament::Engine::create(filament::Engine::Backend::METAL);
    
    // 3. Create the SwapChain using the CAMetalLayer
    _swapChain = _engine->createSwapChain((__bridge void*)metalLayer);
    
    // 4. Create Renderer
    _renderer = _engine->createRenderer();
    
    // 5. Create Scene
    _scene = _engine->createScene();
    
    // 6. Create Camera and attach it to an Entity
    _cameraEntity = utils::EntityManager::get().create();
    _camera = _engine->createCamera(_cameraEntity);
    
    // 7. Create View and bind Scene + Camera
    _view = _engine->createView();
    _view->setScene(_scene);
    _view->setCamera(_camera);
    
    // Set up default clear color (slate/dark theme)
    _clearColor[0] = 0.05f;
    _clearColor[1] = 0.05f;
    _clearColor[2] = 0.08f;
    _clearColor[3] = 1.0f;
    
    // 8. Start display loop using CADisplayLink
    _displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(renderLoop)];
    [_displayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    
    CGFloat scale = self.contentScaleFactor;
    uint32_t width = self.bounds.size.width * scale;
    uint32_t height = self.bounds.size.height * scale;
    
    // Update Filament viewport size
    _view->setViewport({0, 0, width, height});
    
    // Calculate aspect ratio and update camera projection
    double aspect = (double)width / (double)height;
    _camera->setProjection(45.0, aspect, 0.1, 100.0, filament::Camera::Fov::VERTICAL);
    _camera->lookAt({0.0, 0.0, 4.0}, {0.0, 0.0, 0.0}, {0.0, 1.0, 0.0});
}

- (void)setBackgroundColorRed:(float)r green:(float)g blue:(float)b alpha:(float)a {
    _clearColor[0] = r;
    _clearColor[1] = g;
    _clearColor[2] = b;
    _clearColor[3] = a;
}

- (void)renderLoop {
    if (_renderer && _swapChain && _view) {
        filament::Renderer::ClearOptions clearOptions{};
        clearOptions.clearColor = {_clearColor[0], _clearColor[1], _clearColor[2], _clearColor[3]};
        clearOptions.clear = true;
        _renderer->setClearOptions(clearOptions);
        
        if (_renderer->beginFrame(_swapChain)) {
            _renderer->render(_view);
            _renderer->endFrame();
        }
    }
}

- (void)dealloc {
    [_displayLink invalidate];
    
    if (_engine) {
        _engine->destroyCameraComponent(_cameraEntity);
        utils::EntityManager::get().destroy(_cameraEntity);
        
        _engine->destroy(_view);
        _engine->destroy(_scene);
        _engine->destroy(_renderer);
        _engine->destroy(_swapChain);
        
        filament::Engine::destroy(&_engine);
    }
}

@end
