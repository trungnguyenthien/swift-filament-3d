#ifndef FILAMENT_APP_CORE_H
#define FILAMENT_APP_CORE_H

#include <filament/Engine.h>
#include <filament/Scene.h>
#include <filament/LightManager.h>
#include <utils/Entity.h>
#include <math/vec3.h>
#include <math/mat4.h>

/**
 * FilamentAppCore
 * 
 * Đây là lớp C++ thuần túy, hoàn toàn độc lập với nền tảng (Platform-Independent).
 * Lớp này có thể được chia sẻ trực tiếp với Android (thông qua JNI) hoặc các nền tảng khác
 * để tái sử dụng toàn bộ logic quản lý cảnh 3D của Google Filament.
 */
class FilamentAppCore {
public:
    FilamentAppCore(filament::Engine* engine, filament::Scene* scene);
    ~FilamentAppCore();

    // Thiết lập hệ thống ánh sáng PBR (Directional Light / Sunlight)
    void setupLighting();

    // Thiết lập mô hình học 3D (Triangle) sử dụng Material biên dịch truyền vào từ Bundle
    void setupGeometry(const void* materialData, size_t materialSize);

    // Cập nhật hoạt cảnh thời gian thực (ví dụ: quay nguồn sáng hoặc vật thể)
    void update(float deltaTime);

    // Nhận màu cơ bản từ Swift/UI
    void setBaseColor(float r, float g, float b);

    // Tính toán màu động (Hiệu ứng nhịp thở - Breathing) để render ra màn hình
    filament::math::float4 getAnimatedColor() const;

    // Thay đổi cường độ ánh sáng
    void setLightIntensity(float intensity);

private:
    filament::Engine* mEngine;
    filament::Scene* mScene;

    utils::Entity mSunlightEntity;
    utils::Entity mMeshEntity;
    
    filament::VertexBuffer* mVertexBuffer = nullptr;
    filament::IndexBuffer* mIndexBuffer = nullptr;
    filament::Material* mMaterial = nullptr;
    filament::MaterialInstance* mMaterialInstance = nullptr;

    float mAccumulatedTime;
    float mLightIntensity;
    
    filament::math::float4 mBaseColor;
};

#endif // FILAMENT_APP_CORE_H
