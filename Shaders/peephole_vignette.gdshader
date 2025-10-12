shader_type canvas_item;
render_mode unshaded;

// Screen sampling
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

// Peephole + visual controls
uniform vec2  center = vec2(0.5, 0.5);
uniform float barrel = -0.35;

uniform float peephole_radius   = 0.48;
uniform float peephole_softness = 0.06;

uniform float vignette_radius    = 0.60;
uniform float vignette_softness  = 0.35;
uniform float vignette_intensity = 0.90;

uniform float chroma_aberration = 0.002;
uniform float edge_blur = 0.002;

uniform float grain_intensity = 0.02;
uniform float grain_speed     = 12.0;

// New: brightness multiplier applied at the end
uniform float exposure = 1.25;

vec2 clamp01(vec2 v) { return clamp(v, vec2(0.0), vec2(1.0)); }

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 345.45));
    p += dot(p, p + 34.345);
    return fract(p.x * p.y);
}

vec4 blur5(sampler2D tex, vec2 uv, vec2 texel_size, float amt) {
    if (amt <= 0.0) return texture(tex, uv);
    vec2 o = texel_size * amt;
    vec4 c = texture(tex, uv);
    c += texture(tex, uv + vec2( o.x, 0.0));
    c += texture(tex, uv + vec2(-o.x, 0.0));
    c += texture(tex, uv + vec2(0.0,  o.y));
    c += texture(tex, uv + vec2(0.0, -o.y));
    return c * 0.2;
}

void fragment() {
    vec2 suv   = SCREEN_UV;
    vec2 texel = SCREEN_PIXEL_SIZE;

    // --- Correct aspect handling (keeps peephole perfectly circular) ---
    float aspect = (1.0 / texel.y) / (1.0 / texel.x); // height / width
    vec2 d_raw = suv - center;
    vec2 d = vec2(d_raw.x, d_raw.y * aspect);
    float r  = length(d);
    float r2 = r * r;

    // Barrel distortion
    float r_distorted = r * (1.0 + barrel * r2);
    vec2 dir = (r > 0.0) ? normalize(d) : vec2(0.0);
    vec2 pos2 = dir * r_distorted;

    // Convert back to screen UV
    vec2 uv_d = center + vec2(pos2.x, pos2.y / aspect);

    // Chromatic aberration (using corrected direction)
    vec2 ca  = vec2(dir.x, dir.y / aspect);
    ca = normalize(ca) * chroma_aberration;

    // Edge blur strength grows toward rim
    float rim = smoothstep(0.0, 1.0, r);
    float blur_amt = edge_blur * rim * 1000.0;

    // Sample screen with CA + blur
    vec4 col_r = blur5(SCREEN_TEXTURE, clamp01(uv_d + ca), texel, blur_amt);
    vec4 col_g = blur5(SCREEN_TEXTURE, clamp01(uv_d     ), texel, blur_amt);
    vec4 col_b = blur5(SCREEN_TEXTURE, clamp01(uv_d - ca), texel, blur_amt);
    vec4 col = vec4(col_r.r, col_g.g, col_b.b, 1.0);

    // Vignette
    float vig = smoothstep(vignette_radius, vignette_radius - vignette_softness, r);
    col.rgb *= mix(1.0, 1.0 - vignette_intensity, clamp(vig, 0.0, 1.0));

    // Film grain
    float n = hash21(suv * vec2(1920.0, 1080.0) + TIME * grain_speed);
    col.rgb = mix(col.rgb, col.rgb + (n - 0.5), grain_intensity);

    // Peephole mask (perfect circle)
    float hole = 1.0 - smoothstep(peephole_radius, peephole_radius + peephole_softness, r);
    col.rgb *= hole;

    // Final brightness tweak
    col.rgb *= exposure;

    COLOR = col;
}
