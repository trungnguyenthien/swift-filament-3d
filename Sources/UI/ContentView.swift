import SwiftUI

struct ContentView: View {
    @State private var backgroundColor: Color = .purple
    
    var body: some View {
        ZStack {
            // Elegant dark premium background
            Color(red: 0.05, green: 0.05, blue: 0.08)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Title and Header
                VStack(spacing: 4) {
                    Text("Filament 3D Engine")
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Metal Graphics & Google Filament")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.top, 20)
                
                // 3D View container with Glassmorphic shadow/border
                ZStack {
                    FilamentViewControllerRepresentable(backgroundColor: $backgroundColor)
                        .cornerRadius(24)
                        .shadow(color: backgroundColor.opacity(0.3), radius: 30, x: 0, y: 15)
                }
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Interactive controls
                VStack(spacing: 12) {
                    Text("Chọn màu nền 3D Real-time")
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .fontWeight(.medium)
                    
                    HStack(spacing: 16) {
                        ColorButton(color: .purple, activeColor: $backgroundColor)
                        ColorButton(color: .blue, activeColor: $backgroundColor)
                        ColorButton(color: .orange, activeColor: $backgroundColor)
                        ColorButton(color: .red, activeColor: $backgroundColor)
                        ColorButton(color: .green, activeColor: $backgroundColor)
                    }
                }
                .padding(.vertical, 16)
                .padding(.horizontal, 24)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white.opacity(0.03))
                        .background(Color.white.opacity(0.01))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
    }
}

struct ColorButton: View {
    let color: Color
    @Binding var activeColor: Color
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                activeColor = color
            }
        }) {
            Circle()
                .fill(color)
                .frame(width: 44, height: 44)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: activeColor == color ? 3 : 0)
                        .scaleEffect(activeColor == color ? 1.0 : 0.8)
                )
                .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 4)
        }
    }
}

// Representable to wrap our FilamentView
struct FilamentViewControllerRepresentable: UIViewRepresentable {
    @Binding var backgroundColor: Color
    
    func makeUIView(context: Context) -> FilamentView {
        let view = FilamentView()
        return view
    }
    
    func updateUIView(_ uiView: FilamentView, context: Context) {
        // Convert SwiftUI Color to RGB components
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        UIColor(backgroundColor).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        // Pass values to Filament view
        uiView.setBackgroundColorRed(Float(red), green: Float(green), blue: Float(blue), alpha: Float(alpha))
    }
}
