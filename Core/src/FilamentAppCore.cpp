#include "FilamentAppCore.h"
#include <utils/EntityManager.h>
#include <cmath>

// Filament buffer and manager C++ headers
#include <filament/VertexBuffer.h>
#include <filament/IndexBuffer.h>
#include <filament/Material.h>
#include <filament/MaterialInstance.h>
#include <filament/RenderableManager.h>
#include <filament/TransformManager.h>

using namespace filament;
using namespace utils;

// Hàm normalize tự thiết lập độc lập để đảm bảo tương thích 100% trên các nền tảng
static math::float3 safeNormalize(const math::float3& v) {
    float length = std::sqrt(v[0]*v[0] + v[1]*v[1] + v[2]*v[2]);
    return length > 0.0f ? v / length : v;
}

FilamentAppCore::FilamentAppCore(Engine* engine, Scene* scene)
    : mEngine(engine), mScene(scene), mAccumulatedTime(0.0f), mLightIntensity(80000.0f) {
    mBaseColor = {0.05f, 0.05f, 0.08f, 1.0f}; // Mặc định là màu tối
}

FilamentAppCore::~FilamentAppCore() {
    if (mEngine) {
        mEngine->destroy(mSunlightEntity);
        EntityManager::get().destroy(mSunlightEntity);

        // Hủy giải phóng các tài nguyên đồ họa của Mesh 3D để tránh rò rỉ bộ nhớ
        if (mVertexBuffer) mEngine->destroy(mVertexBuffer);
        if (mIndexBuffer) mEngine->destroy(mIndexBuffer);
        if (mMaterialInstance) mEngine->destroy(mMaterialInstance);
        if (mMaterial) mEngine->destroy(mMaterial);
        
        mEngine->destroy(mMeshEntity);
        EntityManager::get().destroy(mMeshEntity);
    }
}

void FilamentAppCore::setupLighting() {
    // 1. Tạo Entity nguồn sáng mới
    mSunlightEntity = EntityManager::get().create();
    
    // 2. Thiết lập cấu hình nguồn sáng Directional (mặt trời)
    LightManager::Builder(LightManager::Type::DIRECTIONAL)
        .color(math::float3({0.98f, 0.92f, 0.85f})) // Ánh sáng mặt trời tự nhiên hơi ấm (RGB)
        .intensity(mLightIntensity)
        .direction({0.5f, -1.0f, -0.8f}) // Hướng chéo từ trên xuống
        .castShadows(true)
        .build(*mEngine, mSunlightEntity);
        
    // 3. Đưa nguồn sáng vào trong Scene
    mScene->addEntity(mSunlightEntity);
}

void FilamentAppCore::setupGeometry(const void* materialData, size_t materialSize) {
    // 1. Khởi tạo Material từ payload nhị phân được truyền vào từ Bundle
    mMaterial = Material::Builder()
        .package(materialData, materialSize)
        .build(*mEngine);
        
    mMaterialInstance = mMaterial->createInstance();
    // Đặt màu sắc ban đầu sáng rực rỡ để nổi bật trên nền tối
    mMaterialInstance->setParameter("color", math::float4{1.0f, 0.85f, 0.35f, 1.0f});
    
    // 2. Định nghĩa cấu trúc đỉnh của tam giác
    struct Vertex {
        math::float3 position;
    };
    
    // Tạo tam giác 3D cân lớn nằm ở vị trí trung tâm
    static const Vertex TRIANGLE_VERTICES[3] = {
        { { -0.7f, -0.5f, 0.0f } },
        { {  0.7f, -0.5f, 0.0f } },
        { {  0.0f,  0.7f, 0.0f } }
    };
    
    static const uint16_t TRIANGLE_INDICES[3] = { 0, 1, 2 };
    
    // 3. Tạo Vertex Buffer
    mVertexBuffer = VertexBuffer::Builder()
        .vertexCount(3)
        .bufferCount(1)
        .attribute(VertexAttribute::POSITION, 0, VertexBuffer::AttributeType::FLOAT3, 0, sizeof(Vertex))
        .build(*mEngine);
        
    mVertexBuffer->setBufferAt(*mEngine, 0,
        VertexBuffer::BufferDescriptor(TRIANGLE_VERTICES, sizeof(TRIANGLE_VERTICES), nullptr));
        
    // 4. Tạo Index Buffer sử dụng kiểu USHORT (uint16_t)
    mIndexBuffer = IndexBuffer::Builder()
        .indexCount(3)
        .bufferType(IndexBuffer::IndexType::USHORT)
        .build(*mEngine);
        
    mIndexBuffer->setBuffer(*mEngine,
        IndexBuffer::BufferDescriptor(TRIANGLE_INDICES, sizeof(TRIANGLE_INDICES), nullptr));
        
    // 5. Đăng ký mesh trong TransformManager của Filament để cho phép dịch chuyển/xoay
    mMeshEntity = EntityManager::get().create();
    mEngine->getTransformManager().create(mMeshEntity);
    
    // 6. Xây dựng cấu trúc Renderable
    RenderableManager::Builder(1)
        .boundingBox({ { 0.0f, 0.0f, 0.0f }, { 1.0f, 1.0f, 1.0f } })
        .geometry(0, RenderableManager::PrimitiveType::TRIANGLES, mVertexBuffer, mIndexBuffer, 0, 3)
        .material(0, mMaterialInstance)
        .culling(false) // Tắt culling để nhìn thấy tam giác từ cả 2 mặt khi xoay tròn
        .castShadows(false)
        .receiveShadows(false)
        .build(*mEngine, mMeshEntity);
        
    // 7. Đưa vật thể vào Scene để render
    mScene->addEntity(mMeshEntity);
}

void FilamentAppCore::update(float deltaTime) {
    mAccumulatedTime += deltaTime;
    
    // Mô phỏng nguồn sáng quay chậm xung quanh Scene (chu kỳ mặt trời quay)
    float speed = 0.8f;
    float cosTime = std::cos(mAccumulatedTime * speed);
    float sinTime = std::sin(mAccumulatedTime * speed);
    
    math::float3 dynamicDirection = safeNormalize(math::float3{cosTime, -1.0f, sinTime});
    
    auto& lm = mEngine->getLightManager();
    auto instance = lm.getInstance(mSunlightEntity);
    if (instance) {
        lm.setDirection(instance, dynamicDirection);
    }
    
    // Thực hiện quay xoắn 3D hình tam giác theo thời gian thực
    auto& tm = mEngine->getTransformManager();
    auto transformInstance = tm.getInstance(mMeshEntity);
    if (transformInstance) {
        // Tạo ma trận xoay quanh cả 2 trục Y và Z cùng một lúc để tạo hiệu ứng 3D sâu sắc
        math::mat4f rotation = math::mat4f::rotation(mAccumulatedTime * 1.6f, math::float3{0.2f, 1.0f, 0.5f});
        tm.setTransform(transformInstance, rotation);
    }
}

void FilamentAppCore::setBaseColor(float r, float g, float b) {
    mBaseColor = {r, g, b, 1.0f};
}

filament::math::float4 FilamentAppCore::getAnimatedColor() const {
    // Tạo hiệu ứng thở (breathing effect) dao động độ sáng từ 80% đến 120%
    float pulse = std::sin(mAccumulatedTime * 2.5f) * 0.2f + 1.0f;
    return {
        std::min(mBaseColor[0] * pulse, 1.0f),
        std::min(mBaseColor[1] * pulse, 1.0f),
        std::min(mBaseColor[2] * pulse, 1.0f),
        1.0f
    };
}

void FilamentAppCore::setLightIntensity(float intensity) {
    mLightIntensity = intensity;
    auto& lm = mEngine->getLightManager();
    auto instance = lm.getInstance(mSunlightEntity);
    if (instance) {
        lm.setIntensity(instance, mLightIntensity);
    }
}
