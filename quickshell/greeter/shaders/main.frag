#version 440

// qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o main.frag.qsb main.frag



layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float time;
  float cellSize;
  vec2 resolution;
  vec4 backgroundColor;
  vec4 lowColor;
  vec4 midColor;
  vec4 highColor;
};

float hash(float n) { return fract(sin(n * 12.989812129898) * 43758.5363738393); }

void main() {
  vec2 px = qt_TexCoord0 * resolution;
  vec2 uv = (2.0 * px - resolution.xy) / resolution.y;



  fragColor = vec4(0.0, 0.0, 0.0, 1.0);
}