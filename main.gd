extends Node3D

# ============================================================
# REALITIES OF UNIVERSE  -  SPACE SIMULATOR
# WERSJA 1.3  |  GODOT 4.x  |  skrypt main.gd na głównym Node3D
#
# ZASADA GRY
#  1. Kapitan Adam tylko mówi: leć w kosmos i zbieraj kule.
#  2. Wsiadasz do rakiety (E przy rakiecie), start jest automatyczny,
#     potem STEROWANIE JEST TWOJE (wolny lot swobodny, bez autopilota).
#  3. WYLĄDUJ na planecie lub księżycu (nisko nad powierzchnią naciśnij L):
#     wlot w atmosferę i jesteś na płaskiej powierzchni. Zakopana kula
#     leży w losowym miejscu - znajdź ją DETEKTOREM i WYKOP KILOFEM (LPM).
#     Słońce, Ziemia i gazowe olbrzymy nie mają twardej powierzchni:
#     tam kulę i odłamki zbierasz w locie, nisko nad ciałem.
#  4. NA POWIERZCHNI SĄ ODŁAMKI (każdy daje $) i ZŁOŻA (3 uderzenia kilofem).
#  5. B = powrót na Ziemię (odłamki odnawiają się). Przy stojaku E =
#     postawienie kuli. W STOCZNI ROU (konsola obok bazy) za pieniądze
#     kupujesz lepsze statki: ROU-02 i ROU-03.
#  6. 5 OKIEN ZAPISU (menu na starcie, F10 w grze = zapis i powrót do menu).
#     Przy każdym oknie jest opcja WYCZYŚĆ. Postęp zapisuje się sam.
#  7. Ciała niebieskie w promieniu 70 km są PODPISANE (nazwa + dystans).
#  8. PO POSTAWIENIU WSZYSTKICH KUL dostajesz PRZEPUSTKĘ VIP, która odblokowuje
#     sekretną PLANETĘ X (360 km od Ziemi, za Plutonem) z własną kulą i bogatymi odłamkami.
#  9. Z przepustką VIP kupisz w stoczni statek UFO (zwykły lot 3000 m/s, hiper 15000 m/s).
# 10. TELEPORT-PIERŚCIEŃ wisi wysoko nad bazą (przed Tobą po starcie). Przeleć przez
#     niego statkiem, a trafisz do MGŁAWICY ORIONA (kryształy +$150, Trapez Oriona).
#     Powrót: drugi pierścień w mgławicy.
# 11. W mgławicy mieszka BOSS: jednooki CYKLOP z długim paskiem życia. Po wlocie
#     dostajesz BLASTER (LPM lub F). Oko to słaby punkt (x3). Cyklop strzela kulami,
#     ma 3 fazy. Wygrana = $3000, Cyklop odradza się przy każdym wejściu.
#
# STEROWANIE W LOCIE
#  MYSZ   - kierunek (góra/dół, lewo/prawo)
#  W / S  - więcej / mniej ciągu      X - zatrzymaj silnik
#  A / D  - przesunięcie w bok        SPACJA / CTRL - góra / dół
#  Q / E  - przechył                  SHIFT - HIPER (długie dystanse)
#  TAB    - następny cel              B - powrót do bazy
#
# REALIZM: planety to proceduralne shadery (kratery, kontynenty,
# pasy gazowych olbrzymów, pierścienie Saturna, atmosfery, chmury).
# Rozmiary i odległości są SKOMPRESOWANE (inaczej lot trwałby lata),
# ale kolejność i proporcje są zachowane. Własne tekstury możesz
# dodać później (patrz _make_planet_material).
# ============================================================

# ============================================================
# USTAWIENIA
# ============================================================

const WALK_SPEED := 6.0
const RUN_SPEED := 10.0
const JUMP_VELOCITY := 5.5
const GRAVITY := 18.0
const ACCELERATION := 45.0
const MOUSE_SENSITIVITY := 0.002
const FLIGHT_MOUSE_SENSITIVITY := 0.0016
const SKY_CONSTELLATION_COUNT := 15

const COUNTDOWN_TIME := 3.0
const INTERACT_DISTANCE := 8.0
const TALK_DISTANCE := 4.5

const EARTH_RADIUS := 1800.0
const EARTH_ORBIT := 70000.0
const SUN_DIRECTION := Vector3(-0.55, 0.62, -0.56)

const LIFTOFF_DURATION := 9.0
const MIN_NEAR_SPEED := 25.0
const SHIP_CLEARANCE := 22.0
const HYPER_BONUS := 300.0

const ORB_HOVER := 18.0
const ORB_BONUS := 50
const PLAYER_SHARD_PICKUP := 4.5
const PLAYER_ORB_PICKUP := 24.0
const PICKUP_SCAN_ALTITUDE := 800.0
const SURFACE_SPEED_LIMIT := 8.0
const SHARD_RESPAWN := true

const SHOP_POSITION := Vector3(10, 0, 8)
const SHOP_DISTANCE := 4.0

const WORKSHOP_POSITION := Vector3(32, 0, -8)
const WORKSHOP_SIZE := Vector3(14, 4.5, 10)
const MECHANIC_POSITION := Vector3(35.2, 0, -8)
const MECHANIC_DISTANCE := 3.6
const UPGRADE_BASE_COST := 300
const UPGRADE_COST_STEP := 100
const UPGRADE_SPEED := 50.0
const MAX_UPGRADES := 25

const SURFACE_CENTER := Vector3(0, 0, -60000)
const LAND_ALTITUDE := 350.0
const SURFACE_SCALE := 0.5
const LABEL_DISTANCE := 70000.0

const NEBULA_CENTER := Vector3(0, 40000, 480000)
const NEBULA_PORTAL_DISTANCE := 11000.0
const NEBULA_SHARD_VALUE := 150
const EARTH_PORTAL_POS := Vector3(0, 1200, -2600)
const PORTAL_RADIUS := 90.0

const BOSS_MAX_HP := 3000.0
const BOSS_ANCHOR := Vector3(0, 600, -3500)
const BOSS_RADIUS := 520.0
const BOSS_REWARD := 3000
const BLASTER_COOLDOWN := 0.14
const BOLT_SPEED := 8000.0
const BOLT_LIFE := 3.0
const BOLT_DAMAGE := 12.0

const ORION_ORIGIN := Vector3(0, 0, 11000)
const ORION_SCALE_LY := 30.0
const ORION_STAR_COUNT := 7

const BM := 1000000.0
const TELESCOPE_POSITION := Vector3(-10, 0, 10)
const TELESCOPE_DISTANCE := 3.6
const TELESCOPE_HINT := "W bazie stoi teleskop. Możesz przez niego obserwować wiele gwiazdozbiorów, na przykład Oriona, Wielki Wóz albo Skorpiona."
const SKY_COLORS := {
    "Betelgeza": Color(1.0, 0.62, 0.42), "Antares": Color(1.0, 0.5, 0.35),
    "Aldebaran": Color(1.0, 0.74, 0.46), "Arktur": Color(1.0, 0.76, 0.5),
    "Rigel": Color(0.7, 0.8, 1.0), "Syriusz": Color(0.85, 0.93, 1.0),
    "Wega": Color(0.85, 0.9, 1.0), "Deneb": Color(0.9, 0.93, 1.0),
    "Polluks": Color(1.0, 0.85, 0.6), "Regulus": Color(0.75, 0.85, 1.0),
    "Altair": Color(0.95, 0.96, 1.0), "Kochab": Color(1.0, 0.78, 0.5),
    "Szedar": Color(1.0, 0.82, 0.6), "Mirach": Color(1.0, 0.7, 0.5)
}
const TYMON_HINT := "Za Plutonem krąży planeta karłowata Makemake. Mój stary kolega, kapitan Tymon, rozbił się tam lata temu. Ma coś lepszego do strzelania. Znajdź go, a da Ci ulepszony blaster."
const BM_DIALOGUE := "Jeszcze jedno: odległości w kosmosie liczymy w betametrach. Skrót Bm oznacza betametr, czyli tysiąc kilometrów. Do Księżyca jest około 384 Bm, czyli 384 tysiące kilometrów. A Bm/s to betametry na sekundę."
const LY_M := 9.4607e15
const AU_M := 1.495978707e11
const ORION_REAL_PER_GAME := LY_M / ORION_SCALE_LY
const ORION_STAR_REWARD := 300
const ORION_COMPLETE_REWARD := 5000
const GUARD_REWARD := 200
const GUARD_AGGRO := 8000.0
const SHIP_MAX_HP := 100.0

const CAMERA_FAR := 700000.0

const SLAB_HALF := 60.0
const GROUND_PATCH_RADIUS := 520.0
const GRASS_MASK_SIZE := 192
const GRASS_RADIUS := 400.0
const GRASS_CHUNK := 80.0
const GRASS_SPACING := 2.0
const GRASS_VIEW := 200.0

const BOSS_CHARGE_TIME := 0.9
const BOSS_GLOW_BASE := 1.3

const STAND_CENTER := Vector3(0, 0, 36)
const CAPTAIN_POSITION := Vector3(-4, 0, 27)

const STAR_COUNT := 900
const STAR_DISTANCE := 300000.0

const OLD_SAVE_PATH := "user://progress.cfg"
const SLOT_COUNT := 5
const AUTOSAVE_INTERVAL := 60.0

enum State { IDLE, COUNTDOWN, LIFTOFF, FLYING, RETURNING, TALKING, SHOP, LANDING, SURFACE, WARP, WORKSHOP, TYMON, TELESCOPE }

# ============================================================
# SHADERY (PROCEDURALNE PLANETY)
# ============================================================

const NOISE_LIB := """
float hash13(vec3 p3) {
    p3 = fract(p3 * 0.1031);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash13(i);
    float b = hash13(i + vec3(1.0, 0.0, 0.0));
    float c = hash13(i + vec3(0.0, 1.0, 0.0));
    float d = hash13(i + vec3(1.0, 1.0, 0.0));
    float e = hash13(i + vec3(0.0, 0.0, 1.0));
    float g = hash13(i + vec3(1.0, 0.0, 1.0));
    float h = hash13(i + vec3(0.0, 1.0, 1.0));
    float k = hash13(i + vec3(1.0, 1.0, 1.0));
    return mix(
        mix(mix(a, b, f.x), mix(c, d, f.x), f.y),
        mix(mix(e, g, f.x), mix(h, k, f.x), f.y),
        f.z
    );
}

float fbm(vec3 p) {
    float amp = 0.5;
    float sum = 0.0;
    for (int i = 0; i < 6; i++) {
        sum += amp * vnoise(p);
        p = p * 2.03 + vec3(17.1, 5.3, 11.7);
        amp *= 0.5;
    }
    float n = sum / 0.984375;
    return clamp((n - 0.5) * 1.5 + 0.5, 0.0, 1.0);
}
"""

const PLANET_SHADER := "shader_type spatial;\n" + NOISE_LIB + """
uniform int kind = 0;
uniform vec4 c0 : source_color = vec4(0.2, 0.2, 0.2, 1.0);
uniform vec4 c1 : source_color = vec4(0.4, 0.4, 0.4, 1.0);
uniform vec4 c2 : source_color = vec4(0.6, 0.6, 0.6, 1.0);
uniform vec4 c3 : source_color = vec4(0.8, 0.8, 0.8, 1.0);
uniform vec4 c4 : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float noise_scale = 3.0;
uniform float crater_amount = 1.0;
uniform float relief = 10.0;
uniform float bands = 12.0;
uniform float turbulence = 1.0;
uniform float storm = 0.0;
uniform float ocean_level = 0.52;
uniform float emission_strength = 3.0;
uniform float seed = 0.0;

varying vec3 dir;

float crater_field(vec3 p) {
    float res = 0.0;
    float sc = 3.0;
    float amp = 1.0;
    for (int k = 0; k < 3; k++) {
        vec3 q = p * sc + float(k) * 13.7;
        vec3 ip = floor(q);
        vec3 fp = fract(q);
        for (int x = -1; x <= 1; x++) {
            for (int y = -1; y <= 1; y++) {
                for (int z = -1; z <= 1; z++) {
                    vec3 g = vec3(float(x), float(y), float(z));
                    vec3 cell = ip + g;
                    float exists = hash13(cell + 3.1);
                    if (exists > 0.6) {
                        vec3 cen = g + vec3(hash13(cell + 1.3), hash13(cell + 7.7), hash13(cell + 9.1));
                        float rad = 0.18 + 0.22 * hash13(cell + 5.5);
                        float d = length(fp - cen) / rad;
                        float bowl = -smoothstep(1.0, 0.0, d);
                        float rim = smoothstep(0.7, 1.0, d) * smoothstep(1.4, 1.0, d) * 0.5;
                        res += (bowl + rim) * amp;
                    }
                }
            }
        }
        sc *= 2.3;
        amp *= 0.6;
    }
    return res;
}

void vertex() {
    dir = normalize(VERTEX);
}

void fragment() {
    vec3 p = dir;
    vec3 col = vec3(0.5);
    float height = 0.0;
    float rough = 0.9;
    float spec = 0.4;

    if (kind == 0) {
        float h = fbm(p * noise_scale + seed);
        float cr = 0.0;
        if (crater_amount > 0.01) {
            cr = crater_field(p + seed * 0.1) * crater_amount;
        }
        float m = clamp(h + cr * 0.15, 0.0, 1.0);
        col = mix(c0.rgb, c1.rgb, smoothstep(0.15, 0.4, m));
        col = mix(col, c2.rgb, smoothstep(0.4, 0.65, m));
        col = mix(col, c3.rgb, smoothstep(0.62, 0.85, m));
        col *= 1.0 + clamp(cr, -1.0, 0.6) * 0.35;
        height = h * 0.5 + cr * 0.4;
    } else if (kind == 1) {
        float lat = p.y;
        vec3 q = vec3(p.x * 3.0, p.y * 14.0, p.z * 3.0);
        float turb = (fbm(q + seed) - 0.5) * turbulence;
        float swirl = (fbm(p * 6.0 + vec3(turb * 2.0) + seed * 2.0) - 0.5) * 0.5 * turbulence;
        float t = lat * bands + turb * 3.0 + swirl * 4.0;
        float v1 = 0.5 + 0.5 * sin(t * 3.14159);
        float v2 = 0.5 + 0.5 * sin(t * 6.2832 + 1.7 + turb * 4.0);
        col = mix(c0.rgb, c1.rgb, v1);
        col = mix(col, c2.rgb, v2 * 0.6);
        col = mix(col, c3.rgb, smoothstep(0.55, 0.9, fbm(p * 10.0 + turb)) * 0.5);
        if (storm > 0.5) {
            float lon = atan(p.x, p.z);
            float dx = lon / 0.4;
            float dy = (lat + 0.3) / 0.11;
            float e = dx * dx + dy * dy;
            col = mix(col, c4.rgb, smoothstep(1.0, 0.25, e));
        }
        rough = 0.55;
        spec = 0.3;
    } else if (kind == 2) {
        float h = fbm(p * noise_scale + seed);
        float land = smoothstep(ocean_level - 0.015, ocean_level + 0.015, h);
        land = max(land, smoothstep(0.985, 0.998, p.y));
        float depth = smoothstep(ocean_level - 0.3, ocean_level, h);
        vec3 ocean_col = mix(c0.rgb, c1.rgb, depth);
        float elev = smoothstep(ocean_level, ocean_level + 0.3, h);
        float detail = fbm(p * noise_scale * 6.0 + seed);
        vec3 land_col = mix(c2.rgb, c3.rgb, clamp(elev * 0.8 + detail * 0.4, 0.0, 1.0));
        col = mix(ocean_col, land_col, land);
        float ice = smoothstep(0.80, 0.9, abs(p.y) + (fbm(p * 7.0) - 0.5) * 0.18);
        col = mix(col, c4.rgb, ice);
        rough = mix(0.18, 0.85, land);
        rough = mix(rough, 0.6, ice);
        spec = mix(0.9, 0.3, land);
        height = land * (elev * 0.5 + detail * 0.5);
    } else {
        float g = fbm(p * noise_scale * 2.0 + vec3(TIME * 0.02));
        float spots = fbm(p * noise_scale * 6.0 - vec3(TIME * 0.04));
        col = mix(c0.rgb, c1.rgb, g);
        col = mix(col, c2.rgb, smoothstep(0.5, 0.85, spots));
        col = mix(col, c3.rgb, smoothstep(0.75, 1.0, spots) * 0.6);
    }

    ALBEDO = (kind == 3) ? vec3(0.0) : col;
    EMISSION = (kind == 3) ? col * emission_strength : vec3(0.0);
    ROUGHNESS = rough;
    SPECULAR = spec;

    if (kind != 3 && relief > 0.0) {
        vec3 dpdx = dFdx(VERTEX);
        vec3 dpdy = dFdy(VERTEX);
        float hx = dFdx(height);
        float hy = dFdy(height);
        vec3 r1 = cross(dpdy, NORMAL);
        vec3 r2 = cross(NORMAL, dpdx);
        float det = dot(dpdx, r1);
        if (abs(det) > 1e-12) {
            vec3 grad = sign(det) * (hx * r1 + hy * r2);
            NORMAL = normalize(abs(det) * NORMAL - relief * grad);
        }
    }
}
"""

const ATMO_SHADER := """
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_back, shadows_disabled;

uniform vec4 glow_color : source_color = vec4(0.4, 0.6, 1.0, 1.0);
uniform float power = 3.0;
uniform float intensity = 1.5;
uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform float day_only = 1.0;

void fragment() {
    float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), power);
    vec3 nw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
    float lit = clamp(dot(nw, sun_dir) * 1.2 + 0.4, 0.0, 1.0);
    lit = mix(1.0, lit, day_only);
    ALBEDO = glow_color.rgb * fres * intensity * lit;
    ALPHA = clamp(fres * lit, 0.0, 1.0);
}
"""

const CLOUD_SHADER := "shader_type spatial;\nrender_mode cull_back;\n" + NOISE_LIB + """
uniform float cloud_scale = 4.0;
uniform float coverage = 0.5;
uniform float seed = 0.0;

varying vec3 dir;

void vertex() {
    dir = normalize(VERTEX);
}

void fragment() {
    float n = fbm(dir * cloud_scale + vec3(seed, 0.0, 0.0));
    float d = fbm(dir * cloud_scale * 3.0 + vec3(0.0, seed, 3.0));
    float a = smoothstep(coverage, coverage + 0.2, n * 0.75 + d * 0.25);
    ALBEDO = vec3(1.0);
    ALPHA = a * 0.92;
    ROUGHNESS = 1.0;
    SPECULAR = 0.0;
}
"""

const RING_SHADER := "shader_type spatial;\nrender_mode cull_disabled;\n" + NOISE_LIB + """
uniform vec4 ring_color : source_color = vec4(0.82, 0.72, 0.52, 1.0);
uniform float inner = 0.58;

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float r = length(p);
    float t = (r - inner) / (1.0 - inner);
    float a = 0.0;
    float shade = 1.0;
    if (t > 0.0 && t < 1.0) {
        float bands = vnoise(vec3(t * 55.0, 0.5, 0.5));
        float fine = vnoise(vec3(t * 220.0, 1.5, 2.5));
        a = 0.3 + 0.55 * bands + 0.15 * fine;
        a *= smoothstep(0.0, 0.06, t) * smoothstep(1.0, 0.92, t);
        a *= 1.0 - 0.95 * smoothstep(0.52, 0.54, t) * smoothstep(0.6, 0.58, t);
        shade = 0.7 + 0.3 * bands;
    }
    ALBEDO = ring_color.rgb * shade;
    ALPHA = clamp(a, 0.0, 1.0);
    ROUGHNESS = 0.9;
}
"""

const SURFACE_SHADER := "shader_type spatial;\n" + NOISE_LIB + """
uniform vec4 c0 : source_color = vec4(0.3, 0.12, 0.06, 1.0);
uniform vec4 c1 : source_color = vec4(0.55, 0.25, 0.12, 1.0);
uniform vec4 c2 : source_color = vec4(0.75, 0.42, 0.24, 1.0);
uniform vec4 c3 : source_color = vec4(0.88, 0.62, 0.45, 1.0);
uniform float craters = 0.5;
uniform float relief = 1.4;
uniform float seed = 0.0;

varying vec3 wpos;

float crater2(vec2 p, float cell, float s) {
    vec2 q = p / cell;
    vec2 ip = floor(q);
    vec2 fp = fract(q);
    float res = 0.0;
    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            vec2 g = vec2(float(x), float(y));
            vec2 id = ip + g;
            float ex = hash13(vec3(id, 3.1 + s));
            if (ex > 0.55) {
                vec2 cen = g + vec2(hash13(vec3(id, 1.3 + s)), hash13(vec3(id, 7.7 + s)));
                float rad = 0.2 + 0.25 * hash13(vec3(id, 5.5 + s));
                float d = length(fp - cen) / rad;
                float bowl = -smoothstep(1.0, 0.0, d);
                float rim = smoothstep(0.75, 1.0, d) * smoothstep(1.35, 1.0, d) * 0.4;
                res += bowl + rim;
            }
        }
    }
    return res;
}

void vertex() {
    wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec2 p = wpos.xz;
    float big = fbm(vec3(p.x * 0.0005, seed, p.y * 0.0005));
    float mid = fbm(vec3(p.x * 0.012, seed + 1.7, p.y * 0.012));
    float fine = fbm(vec3(p.x * 0.3, seed + 3.1, p.y * 0.3));
    float peb = vnoise(vec3(p.x * 1.8, 5.0, p.y * 1.8));

    float h = big * 0.4 + mid * 0.4 + fine * 0.2;

    vec3 col = mix(c0.rgb, c1.rgb, smoothstep(0.25, 0.55, h));
    col = mix(col, c2.rgb, smoothstep(0.5, 0.75, h));
    col = mix(col, c3.rgb, smoothstep(0.7, 0.95, mid) * 0.5);

    float cr = 0.0;
    if (craters > 0.01) {
        cr = (crater2(p, 140.0, seed) + 0.6 * crater2(p + 77.0, 38.0, seed + 2.0)) * craters;
    }

    col *= 0.85 + 0.3 * peb;
    col *= 1.0 + clamp(cr, -1.0, 0.5) * 0.3;

    float height = mid * 0.8 + fine * 0.5 + peb * 0.12 + cr * 1.2;

    ALBEDO = col;
    ROUGHNESS = 0.95;
    SPECULAR = 0.2;

    vec3 dpdx = dFdx(VERTEX);
    vec3 dpdy = dFdy(VERTEX);
    float hx = dFdx(height);
    float hy = dFdy(height);
    vec3 r1 = cross(dpdy, NORMAL);
    vec3 r2 = cross(NORMAL, dpdx);
    float det = dot(dpdx, r1);
    if (abs(det) > 1e-12) {
        vec3 grad = sign(det) * (hx * r1 + hy * r2);
        NORMAL = normalize(abs(det) * NORMAL - relief * grad);
    }
}
"""

const PUFF_SHADER := "shader_type spatial;\nrender_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;\n" + NOISE_LIB + """
uniform float intensity = 1.0;
varying vec3 puff_seed;

float fbm3(vec3 p) {
    float amp = 0.5;
    float sum = 0.0;
    for (int i = 0; i < 3; i++) {
        sum += amp * vnoise(p);
        p = p * 2.1 + vec3(7.7, 3.1, 5.3);
        amp *= 0.5;
    }
    return sum / 0.875;
}

void vertex() {
    puff_seed = MODEL_MATRIX[3].xyz * 0.00013;
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
        vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
        vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
        vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
        vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float r = length(p);
    float falloff = smoothstep(1.0, 0.05, r);
    float n = fbm3(vec3(p * 2.4, 1.0) + puff_seed * 40.0);
    float density = falloff * falloff * (0.25 + 1.1 * n);
    ALBEDO = COLOR.rgb * intensity;
    ALPHA = clamp(density * COLOR.a * 2.0, 0.0, 1.0);
}
"""

const DARK_SHADER := "shader_type spatial;\nrender_mode blend_sub, unshaded, cull_disabled, depth_draw_never, shadows_disabled;\n" + NOISE_LIB + """
varying vec3 puff_seed;

float fbm3(vec3 p) {
    float amp = 0.5;
    float sum = 0.0;
    for (int i = 0; i < 3; i++) {
        sum += amp * vnoise(p);
        p = p * 2.1 + vec3(7.7, 3.1, 5.3);
        amp *= 0.5;
    }
    return sum / 0.875;
}

void vertex() {
    puff_seed = MODEL_MATRIX[3].xyz * 0.00017;
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
        vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
        vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
        vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
        vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float r = length(p);
    float falloff = smoothstep(1.0, 0.1, r);
    float n = fbm3(vec3(p * 2.0, 4.0) + puff_seed * 40.0);
    float density = falloff * falloff * (0.3 + 1.0 * n);
    ALBEDO = COLOR.rgb;
    ALPHA = clamp(density * COLOR.a * 1.5, 0.0, 1.0);
}
"""

const SPRITE_SHADER := "shader_type spatial;\nrender_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;\n" + """
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void vertex() {
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
        vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
        vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
        vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
        vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float r = length(p);
    float core = smoothstep(0.3, 0.0, r);
    float glow = pow(clamp(1.0 - r, 0.0, 1.0), 3.0);
    float spikes = (smoothstep(0.06, 0.0, abs(p.x)) + smoothstep(0.06, 0.0, abs(p.y))) * smoothstep(1.0, 0.0, r) * 0.5;
    float v = core * 2.0 + glow * 0.8 + spikes;
    ALBEDO = COLOR.rgb * tint.rgb * v;
    ALPHA = clamp(v, 0.0, 1.0);
}
"""

const PORTAL_SHADER := "shader_type spatial;\nrender_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;\n" + """
uniform vec4 portal_color : source_color = vec4(1.0, 0.45, 0.9, 1.0);

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float r = length(p);
    float a = atan(p.y, p.x);
    float swirl = sin(a * 5.0 + r * 12.0 - TIME * 2.5) * 0.5 + 0.5;
    float swirl2 = sin(a * 3.0 - r * 7.0 + TIME * 1.7) * 0.5 + 0.5;
    float edge = smoothstep(1.0, 0.85, r);
    float core = smoothstep(0.0, 0.7, r);
    float v = (0.25 + 0.5 * swirl + 0.35 * swirl2) * edge * core + (1.0 - core) * 0.15 * edge;
    ALBEDO = portal_color.rgb * v * 1.6;
    ALPHA = clamp(v, 0.0, 1.0);
}
"""

# ============================================================
# SHADERY: PŁYTA BAZY, TEREN I TRAWA
# ============================================================

const SLAB_SHADER := "shader_type spatial;\n" + NOISE_LIB + """
varying vec3 wpos;

void vertex() {
    wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec2 p = wpos.xz;
    float n = vnoise(vec3(p * 0.9, 1.0)) * 0.5 + vnoise(vec3(p * 4.0, 2.0)) * 0.3 + vnoise(vec3(p * 18.0, 3.0)) * 0.2;
    vec3 col = mix(vec3(0.34, 0.35, 0.37), vec3(0.50, 0.51, 0.52), n);

    vec2 g = abs(fract(p / 10.0 + 0.5) - 0.5) * 10.0;
    float seam = 1.0 - smoothstep(0.03, 0.10, min(g.x, g.y));
    col *= 1.0 - seam * 0.45;

    float edge = max(abs(p.x), abs(p.y));
    float band = smoothstep(57.0, 57.15, edge) * (1.0 - smoothstep(57.9, 58.05, edge));
    col *= 1.0 - 0.25 * smoothstep(58.0, 58.3, edge);
    col = mix(col, vec3(0.95, 0.74, 0.10), band);

    ALBEDO = col;
    ROUGHNESS = 0.9;
    SPECULAR = 0.2;
}
"""

const GROUND_SHADER := "shader_type spatial;\nrender_mode cull_disabled;\n" + NOISE_LIB + """
uniform sampler2D grass_mask : filter_linear, repeat_disable;
uniform float patch_size = 1040.0;
uniform float fade_radius = 520.0;

uniform vec4 dirt_a : source_color = vec4(0.30, 0.22, 0.14, 1.0);
uniform vec4 dirt_b : source_color = vec4(0.45, 0.36, 0.24, 1.0);
uniform vec4 grass_a : source_color = vec4(0.09, 0.26, 0.06, 1.0);
uniform vec4 grass_b : source_color = vec4(0.27, 0.48, 0.11, 1.0);

varying vec3 wpos;

void vertex() {
    wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec2 p = wpos.xz;

    float m = texture(grass_mask, p / patch_size + 0.5).r;
    float big = fbm(vec3(p * 0.03, 1.0));
    float fine = vnoise(vec3(p * 1.7, 2.0));
    float coarse = vnoise(vec3(p * 0.35, 3.0));

    vec3 dirt = mix(dirt_a.rgb, dirt_b.rgb, big * 0.7 + fine * 0.3);
    vec3 grass = mix(grass_a.rgb, grass_b.rgb, coarse * 0.6 + fine * 0.4);

    ALBEDO = mix(dirt, grass, smoothstep(0.15, 0.6, m));
    ROUGHNESS = 1.0;
    SPECULAR = 0.05;

    vec3 up_w = normalize(wpos - vec3(0.0, -1800.2, 0.0));
    NORMAL = normalize((VIEW_MATRIX * vec4(up_w, 0.0)).xyz);

    ALPHA = 1.0 - smoothstep(fade_radius * 0.72, fade_radius, length(p));
}
"""

const GRASS_SHADER := """
shader_type spatial;
render_mode cull_disabled;

void vertex() {
    float h = clamp(VERTEX.y, 0.0, 1.5);
    vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float sway = sin(TIME * 1.7 + w.x * 0.45 + w.z * 0.31) * 0.07 + sin(TIME * 2.9 + w.z * 0.8) * 0.025;
    VERTEX.x += sway * h;
    VERTEX.z += sway * 0.6 * h;
}

void fragment() {
    ALBEDO = COLOR.rgb;
    ROUGHNESS = 0.95;
    SPECULAR = 0.05;
    NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
"""


# ============================================================
# ZMIENNE
# ============================================================

var state: State = State.IDLE

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var ship_camera: Camera3D

var sunlight: DirectionalLight3D
var environment: Environment
var sky_material: ProceduralSkyMaterial
var stars: MultiMeshInstance3D
var star_material: StandardMaterial3D

var rocket: Node3D
var rocket_flame: MeshInstance3D
var rocket_flame_inner: MeshInstance3D
var rocket_light: OmniLight3D
var exhaust: GPUParticles3D

var captain: Node3D
var captain_arms: Array[Node3D] = []
var captain_time := 0.0

var arms: Array[Node3D] = []
var legs: Array[Node3D] = []

var planet_shader: Shader
var atmo_shader: Shader
var cloud_shader: Shader
var ring_shader: Shader

var earth_center := Vector3.ZERO
var sun_position := Vector3.ZERO
var eclip_u := Vector3.RIGHT
var eclip_w := Vector3.BACK
var eclip_n := Vector3.UP

var bodies: Array[Dictionary] = []
var body_index: Dictionary = {}
var atmo_entries: Array[Dictionary] = []
var stand_half := 20.0

var mission_label: Label
var hud_ship_label: Label
var hud_orbs_label: Label
var hud_orb_bar: ProgressBar
var telescope_ui_last := 0.0
var telescope_wide := false
var help_full_check: CheckButton
var status_label: Label
var info_label: Label
var crosshair: Label
var center_label: Label
var counter_label: Label
var toast_label: Label
var marker_label: Label
var controls_label: Label
var fade_rect: ColorRect

var dialogue_panel: PanelContainer
var dialogue_name: Label
var dialogue_text: Label
var dialogue_hint: Label
var dialogue_steps: Array[String] = []
var dialogue_index := 0
var dialogue_typing := 0.0
var saved_pivot_yaw := 0.0
var talked_once := false

var mouse_captured := true
var prompt_showing := false

var countdown := COUNTDOWN_TIME
var game_time := 0.0
var walk_time := 0.0
var camera_pitch := -0.12

var flight_basis := Basis.IDENTITY
var cam_quat := Quaternion.IDENTITY
var ship_velocity := Vector3.ZERO
var throttle := 0.0
var mouse_accum := Vector2.ZERO
var liftoff_time := 0.0
var target_index := -1
var nearest_name := ""
var nearest_surface := 100000.0

var return_phase := 0
var return_timer := 0.0
var fade_alpha := 0.0
var toast_time := 0.0

var collected_count := 0
var placed_count := 0

# ============================================================
# MATERIAŁY (BAZA, ASTRONAUTA, RAKIETA)
# ============================================================

var white_mat: StandardMaterial3D
var blue_mat: StandardMaterial3D
var dark_mat: StandardMaterial3D
var metal_mat: StandardMaterial3D
var orange_mat: StandardMaterial3D
var yellow_mat: StandardMaterial3D
var glass_mat: StandardMaterial3D
var ground_mat: StandardMaterial3D
var red_mat: StandardMaterial3D

var ship_hull_mat: StandardMaterial3D
var ship_accent_mat: StandardMaterial3D
var ship_boosters: Node3D
var rocket_name_label: Label3D
var flame_scale := 1.0

var ships: Array[Dictionary] = []
var owned: Array[bool] = [true, false, false, false]
var equipped := 0
var upgrades: Array[int] = [0, 0, 0, 0]
var mechanic: Node3D
var mechanic_arm: Node3D
var mechanic_time := 0.0
var workshop_panel: PanelContainer
var workshop_text: Label
var workshop_line := ""
var money := 0
var shard_mats: Dictionary = {}
var nearest_index := -1

var shop_panel: PanelContainer
var shop_text: Label
var shop_holo: Node3D
var gain_label: Label
var gain_time := 0.0

var surface_shader: Shader
var surface_root: Node3D
var surface_items: Node3D
var surface_material: ShaderMaterial
var surface_diggables: Array[Dictionary] = []
var surface_shards: Array[Dictionary] = []
var on_surface := false
var surface_gravity := 1.0

var landing_index := -1
var landing_mode := 0
var landing_phase := 0
var landing_timer := 0.0
var landing_dir := Vector3.UP
var landing_start := Vector3.ZERO
var landing_distance := 0.0
var landing_airy := false
var landing_glow := 0.0
var fade_tint := Color(0, 0, 0)

var pickaxe: Node3D
var swing_active := false
var swing_t := 0.0
var swing_hit_done := false
var land_label: Label

var current_slot := 1
var menu_only := false
var play_time := 0.0
var autosave_timer := 0.0
var slot_info_labels: Array[Label] = []
var slot_play_buttons: Array[Button] = []
var slot_clear_buttons: Array[Button] = []
var clear_confirm_slot := -1
var body_labels: Array[Label] = []
var main_total := 0
var vip := false

var ship_is_ufo := false
var rocket_hull_group: Node3D
var ufo_model: Node3D
var ufo_legs: Node3D
var ufo_glow_mat: StandardMaterial3D
var ufo_quat := Quaternion.IDENTITY
var engine_power_now := 0.0

var puff_shader: Shader
var dark_shader: Shader
var sprite_shader: Shader
var portal_shader: Shader

var in_nebula := false
var nebula_root: Node3D
var nebula_shards: Array[Dictionary] = []
var nebula_return_portal: Node3D
var earth_portal_root: Node3D
var portals: Array[Dictionary] = []

var warp_dest := ""
var warp_phase := 0
var warp_timer := 0.0

var has_blaster := false
var help_layer: CanvasLayer
var help_panel: PanelContainer
var help_text: RichTextLabel
var help_status: Label
var help_settings_box: VBoxContainer
var help_hint_check: CheckButton
var help_sens_slider: HSlider
var help_sens_label: Label
var help_tabs: Array[Button] = []
var help_open := false
var help_tab := 0
var help_prev_captured := true
var hud_hints := true
var mouse_scale := 1.0
var telescope_layer: CanvasLayer
var telescope_view: Control
var telescope_info: Label
var telescope_title: Label
var telescope_ra := 83.8
var telescope_dec := 0.0
var telescope_fov := 36.0
var telescope_goto := Vector3.ZERO
var telescope_goto_active := false
var telescope_current := 0
var sky_built := false
var sky_stars: Array[Dictionary] = []
var sky_cons: Array[Dictionary] = []
var sky_dso: Array[Dictionary] = []
var sky_bg := PackedVector3Array()
var sky_bg_mag := PackedFloat32Array()
var observed_cons := {}
var blaster_level := 0
var bolt2_mat: StandardMaterial3D
var bolt2_mesh: CylinderMesh
var bolt2_glow_mat: StandardMaterial3D
var bolt2_glow_mesh: CylinderMesh
var bolt2_flare_mesh: QuadMesh
var tymon: Node3D
var tymon_arm: Node3D
var tymon_collision: CollisionShape3D
var tymon_time := 0.0
var tymon_give_index := -1
var dialogue_speaker := "KAPITAN ADAM"
var blaster_cooldown := 0.0
var blaster_side := true
var bolts: Array[Dictionary] = []
var boss_shots: Array[Dictionary] = []
var boss_root: Node3D
var boss_eye_pivot: Node3D
var boss_light: OmniLight3D
var boss_body_mat: StandardMaterial3D
var boss_iris_mat: StandardMaterial3D
var bolt_mat: StandardMaterial3D
var bolt_mesh: CylinderMesh
var boss_shot_mat: StandardMaterial3D
var boss_shot_mesh: SphereMesh
var bolt_glow_mat: StandardMaterial3D
var bolt_glow_mesh: CylinderMesh
var bolt_flare_mesh: QuadMesh
var boss_homing_mat: StandardMaterial3D
var boss_homing_mesh: SphereMesh
var boss_flare_mesh: QuadMesh
var boss_flare_homing_mesh: QuadMesh
var boss_charge_node: MeshInstance3D
var boss_charge_mat: StandardMaterial3D
var boss_aura_mat: ShaderMaterial
var boss_next_attack := "aimed"
var boss_burst_left := 0
var boss_burst_timer := 0.0
var burst_mesh: SphereMesh
var boss_hp := BOSS_MAX_HP
var boss_alive := false
var boss_phase := 1
var boss_time := 0.0
var boss_fire_timer := 3.0
var boss_hit_flash := 0.0
var ship_hp := SHIP_MAX_HP
var ship_hit_timer := 0.0
var damage_flash := 0.0
var nebula_marker_boss := true
var nebula_marker_mode := 0

var real_tables: Array[Dictionary] = []
var real_per_game_ss := 1.0

var orion_unlocked := false
var orion_rewarded := false
var orion_claimed := {}
var orion_time := 0.0
var orion_root: Node3D
var orion_stars: Array[Dictionary] = []
var orion_lines: Array[Dictionary] = []
var orion_holo_root: Node3D
var orion_holo_stars: Array[MeshInstance3D] = []
var orion_holo_mats: Array[StandardMaterial3D] = []
var orion_holo_lines: Array[Dictionary] = []
var orion_holo_label: Label3D
var boss_bar: ProgressBar
var boss_name_label: Label
var ship_bar: ProgressBar


# ============================================================
# URUCHOMIENIE GRY
# ============================================================

func _ready() -> void:

    randomize()

    _load_settings()

    _setup_input()

    # Bez wybranego okna zapisu pokazujemy tylko menu (świat buduje się po wyborze)

    if not Engine.has_meta("rou_slot"):

        _define_ships()
        _define_bodies()
        _build_slot_menu()

        return

    current_slot = int(Engine.get_meta("rou_slot"))

    _create_materials()
    _create_shaders()
    _define_ships()
    _create_environment()

    _create_bodies()
    _build_real_scale()
    _create_base()
    _create_rocket()
    _create_ufo()
    _create_earth_portal()
    _create_stand()
    _create_captain()
    _create_shop()
    _create_workshop()
    _create_mechanic()
    _create_orion_hologram()
    _create_tymon()
    _create_telescope()

    _create_player()
    _create_pickaxe()
    _create_cameras()

    _create_interface()
    _create_body_labels()
    _create_dialogue_ui()
    _create_boss_ui()
    _create_shop_ui()
    _create_workshop_ui()
    _create_telescope_ui()
    _create_help_ui()
    _create_stars()

    _load_progress()
    _apply_ship_model()
    _update_counters()

    _mp_start()

    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    print("REALITIES OF UNIVERSE - SPACE SIMULATOR")
    print("CIAŁ DO ZEBRANIA: ", bodies.size())


# ============================================================
# STEROWANIE
# ============================================================

func _setup_input() -> void:

    _add_key("move_forward", KEY_W)
    _add_key("move_backward", KEY_S)
    _add_key("move_left", KEY_A)
    _add_key("move_right", KEY_D)

    _add_key("jump", KEY_SPACE)
    _add_key("interact", KEY_E)
    _add_key("run", KEY_SHIFT)
    _add_key("fly_down", KEY_CTRL)
    _add_key("roll_left", KEY_Q)
    _add_key("roll_right", KEY_E)
    _add_key("dialog_exit", KEY_Q)
    _add_key("stop_engine", KEY_X)
    _add_key("next_target", KEY_TAB)
    _add_key("return_base", KEY_B)
    _add_key("land", KEY_L)
    _add_key("fire", KEY_F)
    _add_key("open_menu", KEY_F10)


func _add_key(action: String, keycode: Key) -> void:

    if not InputMap.has_action(action):
        InputMap.add_action(action)

    var event := InputEventKey.new()
    event.physical_keycode = keycode

    InputMap.action_add_event(action, event)


func _unhandled_input(event: InputEvent) -> void:

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
        _toggle_fullscreen()
        return

    if menu_only:
        return

    # Okno pomocy: H otwiera i zamyka, cała reszta wejścia jest wtedy wstrzymana

    if help_open:

        if event is InputEventKey and event.pressed and not event.echo:

            if event.keycode == KEY_H or event.keycode == KEY_ESCAPE:
                _close_help()
            elif event.keycode == KEY_1:
                _help_set_tab(0)
            elif event.keycode == KEY_2:
                _help_set_tab(1)
            elif event.keycode == KEY_3:
                _help_set_tab(2)
            elif event.keycode == KEY_4:
                _help_set_tab(3)
            elif event.is_action_pressed("open_menu"):
                _close_help()
                _return_to_menu()

        return

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:

        if _help_allowed():
            _open_help()

        return

    if event is InputEventMouseMotion and mouse_captured:

        if state == State.FLYING:

            mouse_accum += event.relative

        elif state == State.TELESCOPE:

            _telescope_pan(event.relative)

        elif state == State.IDLE or state == State.SURFACE:

            camera_pivot.rotate_y(
                -event.relative.x * MOUSE_SENSITIVITY * mouse_scale
            )

            camera_pitch -= event.relative.y * MOUSE_SENSITIVITY * mouse_scale
            camera_pitch = clampf(camera_pitch, -0.55, 0.25)

            camera.rotation.x = camera_pitch

    if event is InputEventKey and event.pressed and not event.echo:

        if event.keycode == KEY_ESCAPE:

            mouse_captured = not mouse_captured

            if mouse_captured:
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            else:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

        elif state == State.SHOP:

            if event.keycode == KEY_1:
                _shop_choose(0)
            elif event.keycode == KEY_2:
                _shop_choose(1)
            elif event.keycode == KEY_3:
                _shop_choose(2)
            elif event.keycode == KEY_4:
                _shop_choose(3)
            elif event.is_action_pressed("dialog_exit") or event.is_action_pressed("interact"):
                _close_shop()

        elif state == State.TELESCOPE:

            if event.keycode == KEY_LEFT:
                _telescope_step(-1)
            elif event.keycode == KEY_RIGHT or event.is_action_pressed("next_target"):
                _telescope_step(1)
            elif event.keycode == KEY_UP:
                _telescope_zoom(0.85)
            elif event.keycode == KEY_DOWN:
                _telescope_zoom(1.18)
            elif event.keycode == KEY_V:
                telescope_wide = not telescope_wide
            elif event.is_action_pressed("dialog_exit") or event.is_action_pressed("interact"):
                _close_telescope()
            elif event.is_action_pressed("open_menu"):
                _return_to_menu()

        elif state == State.TYMON:

            if event.is_action_pressed("interact"):
                _tymon_advance()
            elif event.is_action_pressed("dialog_exit"):
                _end_tymon()

        elif state == State.WORKSHOP:

            if event.keycode == KEY_1:
                _workshop_choose(0)
            elif event.keycode == KEY_2:
                _workshop_choose(1)
            elif event.keycode == KEY_3:
                _workshop_choose(2)
            elif event.keycode == KEY_4:
                _workshop_choose(3)
            elif event.is_action_pressed("dialog_exit") or event.is_action_pressed("interact"):
                _close_workshop()
            elif event.is_action_pressed("open_menu"):
                _return_to_menu()

        elif state == State.TALKING and event.is_action_pressed("dialog_exit"):
            _end_dialogue()

        elif event.is_action_pressed("interact"):

            if state == State.TALKING:
                _dialogue_advance()
            elif state == State.SURFACE:
                _surface_interact()
            else:
                _try_interaction()

        elif event.is_action_pressed("next_target"):

            if state == State.FLYING:
                _cycle_target()

        elif event.is_action_pressed("return_base"):

            if state == State.FLYING or state == State.SURFACE:
                _begin_return()

        elif event.is_action_pressed("land"):

            if state == State.FLYING:
                _try_land()

        elif event.is_action_pressed("open_menu"):
            _return_to_menu()

    if event is InputEventMouseButton and event.pressed:

        if not mouse_captured:
            mouse_captured = true
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

        elif state == State.TALKING and event.button_index == MOUSE_BUTTON_LEFT:
            _dialogue_advance()

        elif state == State.SURFACE and event.button_index == MOUSE_BUTTON_LEFT:
            _start_swing()

        elif state == State.TELESCOPE:

            if event.button_index == MOUSE_BUTTON_WHEEL_UP:
                _telescope_zoom(0.85)
            elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
                _telescope_zoom(1.18)


# ============================================================
# MATERIAŁY I SHADERY
# ============================================================

func _create_materials() -> void:

    white_mat = _material(Color(0.9, 0.92, 0.95))
    blue_mat = _material(Color(0.04, 0.18, 0.45))
    dark_mat = _material(Color(0.02, 0.03, 0.05))

    metal_mat = _material(Color(0.4, 0.44, 0.5))
    metal_mat.metallic = 0.85
    metal_mat.roughness = 0.4

    orange_mat = _material(Color(1.0, 0.22, 0.02), true)
    yellow_mat = _material(Color(1.0, 0.75, 0.1), true)

    glass_mat = _material(Color(0.04, 0.5, 0.85))
    glass_mat.metallic = 0.6
    glass_mat.roughness = 0.12

    ground_mat = _material(Color(0.3, 0.31, 0.33))
    ground_mat.roughness = 0.95
    ground_mat.metallic = 0.0

    red_mat = _material(Color(0.75, 0.04, 0.025))

    ship_hull_mat = _material(Color(0.9, 0.92, 0.95))
    ship_accent_mat = _material(Color(0.75, 0.04, 0.025))


func _material(
    color: Color,
    emission: bool = false
) -> StandardMaterial3D:

    var mat := StandardMaterial3D.new()

    mat.albedo_color = color
    mat.metallic = 0.2
    mat.roughness = 0.75

    if emission:

        mat.emission_enabled = true
        mat.emission = color
        mat.emission_energy_multiplier = 2.0

    return mat


func _create_shaders() -> void:

    planet_shader = Shader.new()
    planet_shader.code = PLANET_SHADER

    atmo_shader = Shader.new()
    atmo_shader.code = ATMO_SHADER

    cloud_shader = Shader.new()
    cloud_shader.code = CLOUD_SHADER

    ring_shader = Shader.new()
    ring_shader.code = RING_SHADER

    surface_shader = Shader.new()
    surface_shader.code = SURFACE_SHADER

    puff_shader = Shader.new()
    puff_shader.code = PUFF_SHADER

    dark_shader = Shader.new()
    dark_shader.code = DARK_SHADER

    sprite_shader = Shader.new()
    sprite_shader.code = SPRITE_SHADER

    portal_shader = Shader.new()
    portal_shader.code = PORTAL_SHADER


# ============================================================
# POMOCNICZE TWORZENIE OBIEKTÓW
# ============================================================

func _add_mesh(
    parent: Node3D,
    mesh: Mesh,
    material: Material,
    pos: Vector3,
    rot: Vector3 = Vector3.ZERO,
    scale_value: Vector3 = Vector3.ONE
) -> MeshInstance3D:

    var instance := MeshInstance3D.new()

    instance.mesh = mesh
    instance.material_override = material

    instance.position = pos
    instance.rotation_degrees = rot
    instance.scale = scale_value

    parent.add_child(instance)

    return instance


func _box(
    parent: Node3D,
    size: Vector3,
    material: Material,
    pos: Vector3,
    rot: Vector3 = Vector3.ZERO
) -> MeshInstance3D:

    var mesh := BoxMesh.new()
    mesh.size = size

    return _add_mesh(parent, mesh, material, pos, rot)


func _solid_box(
    size: Vector3,
    material: Material,
    pos: Vector3
) -> StaticBody3D:

    var body := StaticBody3D.new()
    body.position = pos
    add_child(body)

    _box(body, size, material, Vector3.ZERO)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape

    body.add_child(collision)

    return body


func _solid_cylinder(
    radius: float,
    height: float,
    material: Material,
    pos: Vector3
) -> StaticBody3D:

    var body := StaticBody3D.new()
    body.position = pos
    add_child(body)

    _cylinder(body, radius, height, material, Vector3.ZERO)

    var collision := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = radius
    shape.height = height
    collision.shape = shape

    body.add_child(collision)

    return body


func _sphere(
    parent: Node3D,
    radius: float,
    material: Material,
    pos: Vector3
) -> MeshInstance3D:

    var mesh := SphereMesh.new()

    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 24
    mesh.rings = 12

    return _add_mesh(parent, mesh, material, pos)


func _cylinder(
    parent: Node3D,
    radius: float,
    height: float,
    material: Material,
    pos: Vector3
) -> MeshInstance3D:

    var mesh := CylinderMesh.new()

    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = 32

    return _add_mesh(parent, mesh, material, pos)


# ============================================================
# ŚRODOWISKO
# ============================================================

func _create_environment() -> void:

    var world := WorldEnvironment.new()
    environment = Environment.new()

    environment.background_mode = Environment.BG_SKY

    var sky := Sky.new()
    sky_material = ProceduralSkyMaterial.new()

    sky_material.sky_top_color = Color(0.15, 0.35, 0.7)
    sky_material.sky_horizon_color = Color(0.55, 0.7, 0.9)
    sky_material.ground_bottom_color = Color(0.1, 0.12, 0.15)
    sky_material.ground_horizon_color = Color(0.4, 0.5, 0.6)
    sky_material.sun_angle_max = 6.0
    sky_material.sun_curve = 0.3

    sky.sky_material = sky_material
    environment.sky = sky

    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.4, 0.45, 0.6)
    environment.ambient_light_energy = 0.5

    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC

    environment.glow_enabled = true
    environment.glow_intensity = 0.9
    environment.glow_bloom = 0.1

    world.environment = environment
    add_child(world)

    # Kierunek światła jest ustawiany co klatkę: od Słońca do kamery.

    sunlight = DirectionalLight3D.new()

    sunlight.light_energy = 2.0
    sunlight.shadow_enabled = true
    sunlight.directional_shadow_max_distance = 300.0

    add_child(sunlight)


# ============================================================
# UKŁAD SŁONECZNY: DEFINICJE CIAŁ (33 KULE DO ZEBRANIA)
# Promienie i odległości są skompresowane, ale kolejność
# i proporcje zachowane (Słońce największe, Jowisz największą planetą...).
# ============================================================

func _def(
    id: String,
    display_name: String,
    kind: String,
    parent: String,
    r: float,
    orbit: float,
    angle_deg: float,
    style: String,
    colors: Array,
    fact: String,
    opts: Dictionary = {}
) -> void:

    var d := {
        "id": id,
        "name": display_name,
        "kind": kind,
        "parent": parent,
        "r": r,
        "orbit": orbit,
        "angle": deg_to_rad(angle_deg),
        "style": style,
        "colors": colors,
        "fact": fact,
        "tilt": 0.0,
        "spin": 0.05,
        "scale": 3.0,
        "craters": 1.0,
        "bands": 10.0,
        "turb": 1.0,
        "storm": 0.0,
        "ocean": 0.52,
        "emission": 3.0,
        "atmo_power": 3.0,
        "atmo_int": 1.2,
        "atmo_scale": 1.05,
        "retro": false,
        "landable": true,
        "secret": false,
        "g": clampf(0.1 + r / 1800.0 * 0.7, 0.1, 1.0),
        "collected": false,
        "placed": false,
        "pos": Vector3.ZERO,
        "orb_pos": Vector3.ZERO
    }

    for key in opts:
        d[key] = opts[key]

    # Prędkość obrotu powierzchni ograniczona, żeby kule dało się złapać

    var max_spin := SURFACE_SPEED_LIMIT / maxf(r, 1.0)
    d["spin"] = clampf(float(d["spin"]), -max_spin, max_spin)

    if not d["secret"]:
        main_total += 1

    var direction := -1.0 if d["retro"] else 1.0

    d["omega"] = (8.0 / maxf(orbit, 1.0)) * direction
    d["incl"] = (float(id.hash() % 9) - 4.0) * 0.012

    # Kula leży na powierzchni ciała (kierunek zależy od nazwy)

    var lon := float(id.hash() % 628) / 100.0
    var lat := (float((id.hash() >> 3) % 100) / 100.0 - 0.5) * 1.6

    d["orb_dir"] = Vector3(
        cos(lat) * cos(lon),
        sin(lat),
        cos(lat) * sin(lon)
    )

    d["shards"] = []
    d["shard_value"] = 10

    bodies.append(d)
    body_index[id] = bodies.size() - 1


func _define_bodies() -> void:

    # --- SŁOŃCE ---

    _def("sun", "SŁOŃCE", "star", "", 6000.0, 0.0, 0.0, "star",
        [Color(0.9, 0.35, 0.02), Color(1.0, 0.6, 0.1), Color(1.0, 0.82, 0.3), Color(1.0, 0.95, 0.7)],
        "Słońce zawiera 99,86% masy Układu Słonecznego, a jego powierzchnia ma około 5500°C.",
        {"landable": false, "spin": 0.01, "scale": 2.5, "atmo": Color(1.0, 0.55, 0.15), "atmo_power": 2.2, "atmo_int": 2.2, "atmo_scale": 1.08, "atmo_day": false})

    # --- MERKURY ---

    _def("mercury", "MERKURY", "planet", "", 600.0, 32000.0, 200.0, "rocky",
        [Color(0.22, 0.21, 0.2), Color(0.4, 0.38, 0.36), Color(0.58, 0.55, 0.52), Color(0.72, 0.7, 0.66)],
        "Merkury to najmniejsza planeta Układu Słonecznego; jego rok trwa tylko 88 ziemskich dni.",
        {"spin": 0.02, "scale": 3.5, "craters": 1.1})

    # --- WENUS ---

    _def("venus", "WENUS", "planet", "", 1500.0, 50000.0, 120.0, "gas",
        [Color(0.72, 0.5, 0.22), Color(0.9, 0.72, 0.42), Color(0.96, 0.86, 0.62), Color(0.82, 0.62, 0.3)],
        "Wenus jest najgorętszą planetą (około 465°C) przez gęstą atmosferę z dwutlenku węgla.",
        {"spin": -0.01, "tilt": 177.0, "bands": 5.0, "turb": 1.6, "atmo": Color(1.0, 0.8, 0.45), "atmo_power": 2.5, "atmo_int": 1.6})

    # --- ZIEMIA I KSIĘŻYC ---

    _def("earth", "ZIEMIA", "planet", "", 1800.0, EARTH_ORBIT, 0.0, "earth",
        [Color(0.01, 0.06, 0.28), Color(0.03, 0.22, 0.5), Color(0.1, 0.32, 0.08), Color(0.48, 0.4, 0.25), Color(0.95, 0.96, 1.0)],
        "Ziemia to jedyne znane miejsce we Wszechświecie, na którym istnieje życie.",
        {"landable": false, "spin": 0.0, "scale": 2.2, "ocean": 0.5, "clouds": true, "atmo": Color(0.35, 0.6, 1.0), "atmo_power": 3.0, "atmo_int": 1.8, "atmo_scale": 1.06})

    _def("moon", "KSIĘŻYC", "moon", "earth", 500.0, 9000.0, 120.0, "rocky",
        [Color(0.17, 0.17, 0.18), Color(0.38, 0.38, 0.4), Color(0.6, 0.6, 0.62), Color(0.8, 0.8, 0.82)],
        "Księżyc jest oddalony od Ziemi o około 384 400 km, a pierwsi ludzie wylądowali na nim w 1969 roku.",
        {"spin": 0.0, "scale": 3.0, "craters": 1.5})

    # --- MARS ---

    _def("mars", "MARS", "planet", "", 950.0, 92000.0, 300.0, "rocky",
        [Color(0.3, 0.1, 0.05), Color(0.55, 0.24, 0.1), Color(0.76, 0.43, 0.24), Color(0.88, 0.64, 0.46)],
        "Mars ma najwyższy wulkan Układu Słonecznego, Olympus Mons, wysoki na około 22 km.",
        {"spin": 0.05, "tilt": 25.0, "scale": 2.8, "craters": 0.5, "atmo": Color(0.9, 0.55, 0.35), "atmo_power": 4.0, "atmo_int": 0.8, "atmo_scale": 1.03})

    _def("phobos", "FOBOS", "moon", "mars", 30.0, 2200.0, 10.0, "rocky",
        [Color(0.12, 0.1, 0.09), Color(0.25, 0.22, 0.2), Color(0.38, 0.34, 0.3), Color(0.5, 0.45, 0.4)],
        "Fobos okrąża Marsa około trzy razy na dobę marsjańską i powoli zbliża się do planety.",
        {"scale": 4.0, "craters": 2.0, "spin": 0.1})

    _def("deimos", "DEIMOS", "moon", "mars", 22.0, 3600.0, 200.0, "rocky",
        [Color(0.14, 0.12, 0.1), Color(0.28, 0.25, 0.22), Color(0.42, 0.38, 0.34), Color(0.55, 0.5, 0.45)],
        "Deimos to mniejszy z dwóch księżyców Marsa i ma średnicę około 12 km.",
        {"scale": 4.0, "craters": 1.0, "spin": 0.1})

    # --- CERES ---

    _def("ceres", "CERES", "dwarf", "", 260.0, 110000.0, 20.0, "rocky",
        [Color(0.2, 0.19, 0.18), Color(0.38, 0.36, 0.34), Color(0.55, 0.52, 0.5), Color(0.75, 0.72, 0.7)],
        "Ceres to największe ciało w Pasie Planetoid i planeta karłowata.",
        {"scale": 3.0, "craters": 1.2, "spin": 0.08})

    # --- JOWISZ ---

    _def("jupiter", "JOWISZ", "planet", "", 4200.0, 145000.0, 250.0, "gas",
        [Color(0.55, 0.38, 0.25), Color(0.88, 0.78, 0.64), Color(0.7, 0.5, 0.33), Color(0.95, 0.9, 0.8), Color(0.72, 0.28, 0.14)],
        "Jowisz jest największą planetą, a Wielka Czerwona Plama to burza trwająca od setek lat.",
        {"landable": false, "spin": 0.08, "tilt": 3.0, "bands": 15.0, "turb": 1.0, "storm": 1.0, "atmo": Color(0.9, 0.8, 0.65), "atmo_power": 3.0, "atmo_int": 0.6})

    _def("io", "IO", "moon", "jupiter", 520.0, 9000.0, 0.0, "rocky",
        [Color(0.45, 0.25, 0.05), Color(0.85, 0.7, 0.12), Color(0.95, 0.88, 0.35), Color(0.98, 0.95, 0.7)],
        "Io jest najbardziej aktywnym wulkanicznie ciałem w Układzie Słonecznym.",
        {"scale": 5.0, "craters": 0.0})

    _def("europa", "EUROPA", "moon", "jupiter", 450.0, 12500.0, 90.0, "rocky",
        [Color(0.5, 0.35, 0.25), Color(0.78, 0.72, 0.62), Color(0.9, 0.87, 0.8), Color(0.97, 0.96, 0.94)],
        "Pod lodową skorupą Europy kryje się ocean ciekłej wody.",
        {"scale": 7.0, "craters": 0.15})

    _def("ganymede", "GANIMEDES", "moon", "jupiter", 760.0, 17000.0, 200.0, "rocky",
        [Color(0.22, 0.2, 0.18), Color(0.42, 0.38, 0.34), Color(0.62, 0.58, 0.52), Color(0.78, 0.74, 0.68)],
        "Ganimedes jest największym księżycem Układu Słonecznego i jest większy od Merkurego.",
        {"scale": 3.5, "craters": 0.8})

    _def("callisto", "KALLISTO", "moon", "jupiter", 700.0, 23000.0, 300.0, "rocky",
        [Color(0.1, 0.09, 0.08), Color(0.26, 0.23, 0.2), Color(0.42, 0.38, 0.34), Color(0.58, 0.54, 0.5)],
        "Kallisto ma jedną z najstarszych i najbardziej pokrytych kraterami powierzchni w Układzie Słonecznym.",
        {"scale": 3.0, "craters": 1.8})

    # --- SATURN ---

    _def("saturn", "SATURN", "planet", "", 3700.0, 190000.0, 330.0, "gas",
        [Color(0.68, 0.55, 0.35), Color(0.9, 0.8, 0.58), Color(0.78, 0.65, 0.42), Color(0.95, 0.88, 0.7), Color(0.9, 0.8, 0.58)],
        "Saturn ma pierścienie z lodu i skał, a jego średnia gęstość jest mniejsza niż gęstość wody.",
        {"landable": false, "spin": 0.06, "tilt": 26.7, "bands": 20.0, "turb": 0.6, "rings": true, "atmo": Color(0.9, 0.8, 0.55), "atmo_power": 3.0, "atmo_int": 0.5})

    _def("mimas", "MIMAS", "moon", "saturn", 80.0, 8500.0, 20.0, "rocky",
        [Color(0.25, 0.25, 0.26), Color(0.45, 0.45, 0.47), Color(0.65, 0.65, 0.67), Color(0.8, 0.8, 0.82)],
        "Mimas ma ogromny krater Herschela, który zajmuje około jednej trzeciej jego średnicy.",
        {"scale": 4.0, "craters": 2.0})

    _def("enceladus", "ENCELADUS", "moon", "saturn", 100.0, 10500.0, 110.0, "rocky",
        [Color(0.7, 0.74, 0.8), Color(0.88, 0.9, 0.94), Color(0.96, 0.97, 0.99), Color(1.0, 1.0, 1.0)],
        "Enceladus wyrzuca w kosmos gejzery pary wodnej z oceanu ukrytego pod lodem.",
        {"scale": 6.0, "craters": 0.1})

    _def("tethys", "TETHYS", "moon", "saturn", 170.0, 13000.0, 200.0, "rocky",
        [Color(0.5, 0.5, 0.52), Color(0.7, 0.7, 0.72), Color(0.85, 0.85, 0.87), Color(0.95, 0.95, 0.96)],
        "Tethys jest niemal w całości zbudowana z lodu wodnego i ma gigantyczny kanion Ithaca Chasma.",
        {"scale": 4.0, "craters": 0.8})

    _def("dione", "DIONE", "moon", "saturn", 180.0, 15500.0, 290.0, "rocky",
        [Color(0.45, 0.45, 0.47), Color(0.65, 0.65, 0.67), Color(0.82, 0.82, 0.84), Color(0.93, 0.93, 0.94)],
        "Dione to lodowy księżyc Saturna, którego powierzchnię przecinają jasne lodowe klify.",
        {"scale": 4.0, "craters": 0.8})

    _def("rhea", "RHEA", "moon", "saturn", 220.0, 19000.0, 50.0, "rocky",
        [Color(0.4, 0.4, 0.42), Color(0.6, 0.6, 0.62), Color(0.78, 0.78, 0.8), Color(0.9, 0.9, 0.92)],
        "Rhea jest drugim co do wielkości księżycem Saturna.",
        {"scale": 3.5, "craters": 1.2})

    _def("titan", "TYTAN", "moon", "saturn", 780.0, 26000.0, 160.0, "gas",
        [Color(0.7, 0.4, 0.1), Color(0.85, 0.55, 0.18), Color(0.92, 0.68, 0.3), Color(0.78, 0.5, 0.15)],
        "Tytan ma gęstą atmosferę z azotu oraz jeziora ciekłego metanu.",
        {"bands": 3.0, "turb": 0.4, "atmo": Color(0.95, 0.6, 0.2), "atmo_power": 2.0, "atmo_int": 1.4, "atmo_scale": 1.08})

    _def("iapetus", "JAPET", "moon", "saturn", 210.0, 40000.0, 250.0, "rocky",
        [Color(0.06, 0.05, 0.04), Color(0.2, 0.18, 0.15), Color(0.82, 0.8, 0.75), Color(0.93, 0.92, 0.88)],
        "Japet ma jedną półkulę ciemną, a drugą jasną jak lód.",
        {"scale": 1.4, "craters": 1.0})

    # --- URAN ---

    _def("uranus", "URAN", "planet", "", 2300.0, 235000.0, 80.0, "gas",
        [Color(0.5, 0.82, 0.86), Color(0.6, 0.9, 0.92), Color(0.55, 0.86, 0.9), Color(0.68, 0.93, 0.95)],
        "Uran jest obrócony na bok: jego oś jest nachylona o około 98 stopni.",
        {"landable": false, "spin": -0.04, "tilt": 97.8, "bands": 5.0, "turb": 0.2, "atmo": Color(0.5, 0.85, 0.9), "atmo_power": 3.0, "atmo_int": 0.8})

    _def("miranda", "MIRANDA", "moon", "uranus", 90.0, 4400.0, 10.0, "rocky",
        [Color(0.3, 0.3, 0.32), Color(0.5, 0.5, 0.52), Color(0.68, 0.68, 0.7), Color(0.82, 0.82, 0.84)],
        "Miranda ma strome klify i bardzo różnorodny teren.",
        {"scale": 5.0, "craters": 0.7})

    _def("ariel", "ARIEL", "moon", "uranus", 220.0, 5800.0, 80.0, "rocky",
        [Color(0.35, 0.35, 0.37), Color(0.55, 0.55, 0.57), Color(0.72, 0.72, 0.74), Color(0.85, 0.85, 0.87)],
        "Ariel to jasny księżyc Urana pocięty głębokimi dolinami.",
        {"scale": 4.0, "craters": 0.5})

    _def("umbriel", "UMBRIEL", "moon", "uranus", 210.0, 7500.0, 150.0, "rocky",
        [Color(0.1, 0.1, 0.11), Color(0.22, 0.22, 0.24), Color(0.36, 0.36, 0.38), Color(0.5, 0.5, 0.52)],
        "Umbriel to najciemniejszy z dużych księżyców Urana.",
        {"scale": 3.5, "craters": 1.0})

    _def("titania", "TYTANIA", "moon", "uranus", 290.0, 9800.0, 230.0, "rocky",
        [Color(0.28, 0.27, 0.27), Color(0.46, 0.45, 0.45), Color(0.63, 0.62, 0.62), Color(0.78, 0.77, 0.77)],
        "Tytania jest największym księżycem Urana.",
        {"scale": 3.5, "craters": 0.8})

    _def("oberon", "OBERON", "moon", "uranus", 280.0, 12500.0, 300.0, "rocky",
        [Color(0.25, 0.22, 0.2), Color(0.4, 0.36, 0.34), Color(0.55, 0.5, 0.48), Color(0.68, 0.62, 0.6)],
        "Oberon jest drugim co do wielkości księżycem Urana i ma starą, pokrytą kraterami powierzchnię.",
        {"scale": 3.5, "craters": 1.2})

    # --- NEPTUN ---

    _def("neptune", "NEPTUN", "planet", "", 2250.0, 270000.0, 170.0, "gas",
        [Color(0.08, 0.15, 0.6), Color(0.15, 0.3, 0.88), Color(0.1, 0.22, 0.75), Color(0.35, 0.5, 0.95), Color(0.05, 0.1, 0.35)],
        "Na Neptunie wieją najszybsze wiatry w Układzie Słonecznym, nawet ponad 2000 km/h.",
        {"landable": false, "spin": 0.05, "tilt": 28.3, "bands": 7.0, "turb": 0.8, "atmo": Color(0.25, 0.4, 1.0), "atmo_power": 3.0, "atmo_int": 0.9})

    _def("proteus", "PROTEUS", "moon", "neptune", 110.0, 4800.0, 40.0, "rocky",
        [Color(0.14, 0.14, 0.15), Color(0.28, 0.28, 0.3), Color(0.42, 0.42, 0.44), Color(0.55, 0.55, 0.57)],
        "Proteus jest jednym z największych księżyców Neptuna i ma nieregularny kształt.",
        {"scale": 4.0, "craters": 1.6})

    _def("triton", "TRYTON", "moon", "neptune", 500.0, 8500.0, 210.0, "rocky",
        [Color(0.55, 0.5, 0.5), Color(0.75, 0.7, 0.68), Color(0.9, 0.85, 0.82), Color(0.95, 0.9, 0.9)],
        "Tryton krąży wokół Neptuna w przeciwnym kierunku, niż obraca się planeta.",
        {"scale": 4.0, "craters": 0.3, "retro": true})

    # --- PLUTON I CHARON ---

    _def("pluto", "PLUTON", "dwarf", "", 450.0, 305000.0, 40.0, "rocky",
        [Color(0.3, 0.2, 0.15), Color(0.55, 0.4, 0.3), Color(0.82, 0.7, 0.6), Color(0.95, 0.9, 0.85)],
        "Pluton jest planetą karłowatą i został odkryty w 1930 roku.",
        {"spin": 0.03, "tilt": 122.0, "scale": 2.5, "craters": 0.3})

    _def("charon", "CHARON", "moon", "pluto", 240.0, 1600.0, 70.0, "rocky",
        [Color(0.25, 0.24, 0.24), Color(0.45, 0.44, 0.44), Color(0.62, 0.6, 0.6), Color(0.75, 0.73, 0.72)],
        "Charon jest tak duży w porównaniu z Plutonem, że oba ciała krążą wokół wspólnego punktu poza Plutonem.",
        {"scale": 3.0, "craters": 0.6})

    # --- MAKEMAKE (planeta karłowata; na jej powierzchni czeka kapitan Tymon) ---

    _def("makemake", "MAKEMAKE", "dwarf", "", 300.0, 335000.0, 160.0, "rocky",
        [Color(0.3, 0.15, 0.09), Color(0.58, 0.33, 0.2), Color(0.8, 0.56, 0.4), Color(0.95, 0.86, 0.76)],
        "Makemake to planeta karłowata w Pasie Kuipera, odkryta w 2005 roku. Nazwę wzięła od boga stworzenia ludu Rapa Nui z Wyspy Wielkanocnej.",
        {"spin": 0.03, "tilt": 29.0, "scale": 2.5, "craters": 0.25})

    # --- PLANETA X (sekret: odblokowuje ją przepustka VIP) ---

    _def("planet_x", "PLANETA X", "planet", "", 2800.0, 360000.0, 100.0, "rocky",
        [Color(0.08, 0.02, 0.18), Color(0.3, 0.1, 0.5), Color(0.15, 0.7, 0.65), Color(0.95, 0.55, 1.0)],
        "Nazwa „Planeta X” pochodzi od hipotetycznej planety, której szukano na skraju Układu Słonecznego i dzięki której odkryto Plutona. W tej grze naprawdę istnieje!",
        {"secret": true, "spin": 0.03, "tilt": 15.0, "scale": 2.0, "craters": 0.6,
         "atmo": Color(0.4, 1.0, 0.8), "atmo_power": 2.6, "atmo_int": 1.6, "atmo_scale": 1.07})


# ============================================================
# UKŁAD SŁONECZNY: TWORZENIE CIAŁ
# ============================================================

func _compute_layout() -> void:

    earth_center = Vector3(0, -EARTH_RADIUS - 0.2, 0)

    sun_position = earth_center + SUN_DIRECTION.normalized() * EARTH_ORBIT

    eclip_u = (earth_center - sun_position).normalized()
    eclip_w = Vector3(0, 0, 1).cross(eclip_u).normalized()
    eclip_n = eclip_u.cross(eclip_w).normalized()


func _compute_body_pos(b: Dictionary, t: float) -> Vector3:

    var id: String = b["id"]

    if id == "sun":
        return sun_position

    if id == "earth":
        return earth_center

    var parent_id: String = b["parent"]
    var orbit: float = b["orbit"]

    if parent_id == "":

        var a: float = b["angle"]

        return (
            sun_position
            + (eclip_u * cos(a) + eclip_w * sin(a)) * orbit
            + eclip_n * sin(a * 3.0) * orbit * 0.01
        )

    var parent: Dictionary = bodies[body_index[parent_id]]
    var parent_pos: Vector3 = parent["pos"]

    var ang: float = float(b["angle"]) + float(b["omega"]) * t
    var incl: float = b["incl"]

    return (
        parent_pos
        + (eclip_u * cos(ang) + eclip_w * sin(ang)) * orbit
        + eclip_n * sin(ang) * orbit * incl
    )


func _mini_radius(b: Dictionary) -> float:

    if b["id"] == "sun":
        return 2.2

    var r: float = b["r"]

    return clampf(0.55 * sqrt(r / 1000.0), 0.22, 1.7)


func _create_bodies() -> void:

    _compute_layout()
    _define_bodies()

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]

        b["pos"] = _compute_body_pos(b, 0.0)
        b["mini"] = _mini_radius(b)

        # Kula Ziemi leży kilkadziesiąt metrów od bazy (można dojść pieszo)

        if b["id"] == "earth":
            b["orb_dir"] = Vector3(0.07, 1.0, -0.03).normalized()

        # Odłamki są warte więcej im dalej od Ziemi

        var body_pos: Vector3 = b["pos"]
        b["shard_value"] = int(8.0 + body_pos.distance_to(earth_center) / 4000.0)

        _build_body_node(b)

    _update_atmospheres()


func _make_planet_material(b: Dictionary, radius: float) -> ShaderMaterial:

    var mat := ShaderMaterial.new()
    mat.shader = planet_shader

    var style: String = b["style"]
    var kind_value := 0
    var relief := radius * 0.03

    match style:
        "gas":
            kind_value = 1
            relief = 0.0
        "earth":
            kind_value = 2
            relief = radius * 0.004
        "star":
            kind_value = 3
            relief = 0.0
        _:
            kind_value = 0

    mat.set_shader_parameter("kind", kind_value)

    var colors: Array = b["colors"]

    for i in range(5):

        var c: Color = colors[mini(i, colors.size() - 1)]
        mat.set_shader_parameter("c" + str(i), c)

    mat.set_shader_parameter("noise_scale", float(b["scale"]))
    mat.set_shader_parameter("crater_amount", float(b["craters"]))
    mat.set_shader_parameter("relief", relief)
    mat.set_shader_parameter("bands", float(b["bands"]))
    mat.set_shader_parameter("turbulence", float(b["turb"]))
    mat.set_shader_parameter("storm", float(b["storm"]))
    mat.set_shader_parameter("ocean_level", float(b["ocean"]))
    mat.set_shader_parameter("emission_strength", float(b["emission"]))
    mat.set_shader_parameter("seed", float(str(b["id"]).hash() % 1000) * 0.37)

    return mat


func _add_atmosphere(
    parent: Node3D,
    radius: float,
    color: Color,
    power: float,
    intensity: float,
    day_only: bool,
    sun_node: Node3D
) -> MeshInstance3D:

    var mat := ShaderMaterial.new()
    mat.shader = atmo_shader

    mat.set_shader_parameter("glow_color", color)
    mat.set_shader_parameter("power", power)
    mat.set_shader_parameter("intensity", intensity)
    mat.set_shader_parameter("day_only", 1.0 if day_only else 0.0)

    var segs := clampi(int(radius / 15.0), 32, 128)

    var mesh := SphereMesh.new()

    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = segs
    mesh.rings = int(segs * 0.5)

    var instance := MeshInstance3D.new()

    instance.mesh = mesh
    instance.material_override = mat
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    parent.add_child(instance)

    if day_only:
        atmo_entries.append({"mat": mat, "node": sun_node})

    return instance


func _add_rings(parent: Node3D, radius: float) -> void:

    var outer := radius * 2.15
    var inner := radius * 1.25

    var mat := ShaderMaterial.new()
    mat.shader = ring_shader
    mat.set_shader_parameter("inner", inner / outer)

    var mesh := PlaneMesh.new()
    mesh.size = Vector2(outer * 2.0, outer * 2.0)

    var instance := MeshInstance3D.new()

    instance.mesh = mesh
    instance.material_override = mat

    parent.add_child(instance)


func _build_body_node(b: Dictionary) -> void:

    var r: float = b["r"]
    var pos: Vector3 = b["pos"]
    var id: String = b["id"]

    var root := Node3D.new()
    root.name = id.capitalize()
    root.position = pos

    add_child(root)
    b["root"] = root

    # Planeta X jest ukryta do czasu zdobycia przepustki VIP

    root.visible = not b["secret"]

    var tilt := Node3D.new()
    tilt.rotation_degrees.z = float(b["tilt"])

    root.add_child(tilt)

    var spinner := Node3D.new()

    tilt.add_child(spinner)
    b["spinner"] = spinner

    var segs := clampi(int(r / 12.0), 48, 256)

    var mesh := SphereMesh.new()

    mesh.radius = r
    mesh.height = r * 2.0
    mesh.radial_segments = segs
    mesh.rings = int(segs * 0.5)

    # Własne tekstury: tutaj możesz podmienić materiał na StandardMaterial3D
    # z albedo_texture = load("res://planets/" + id + ".jpg")

    _add_mesh(spinner, mesh, _make_planet_material(b, r), Vector3.ZERO)

    # Atmosfera

    if b.has("atmo"):

        var atmo_color: Color = b["atmo"]
        var day_only: bool = b.get("atmo_day", true)

        _add_atmosphere(
            tilt,
            r * float(b["atmo_scale"]),
            atmo_color,
            float(b["atmo_power"]),
            float(b["atmo_int"]),
            day_only,
            root
        )

    # Chmury Ziemi

    if b.get("clouds", false):

        var cloud_spinner := Node3D.new()
        tilt.add_child(cloud_spinner)
        b["cloud"] = cloud_spinner

        var cloud_mat := ShaderMaterial.new()
        cloud_mat.shader = cloud_shader
        cloud_mat.set_shader_parameter("coverage", 0.5)
        cloud_mat.set_shader_parameter("seed", 3.0)

        var cloud_mesh := SphereMesh.new()

        cloud_mesh.radius = r * 1.012
        cloud_mesh.height = r * 2.024
        cloud_mesh.radial_segments = segs
        cloud_mesh.rings = int(segs * 0.5)

        var clouds := _add_mesh(cloud_spinner, cloud_mesh, cloud_mat, Vector3.ZERO)
        clouds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    # Pierścienie

    if b.get("rings", false):
        _add_rings(tilt, r)

    # Kolizja Ziemi (żeby astronauta mógł chodzić po jej powierzchni)

    if id == "earth":

        var body := StaticBody3D.new()
        root.add_child(body)

        var collision := CollisionShape3D.new()
        var shape := SphereShape3D.new()
        shape.radius = r
        collision.shape = shape

        body.add_child(collision)

    # Kula i odłamki leżą na powierzchni i obracają się razem z ciałem

    if b["landable"]:

        # Kula i odłamki są ukryte na powierzchni (po wylądowaniu).
        # W kosmosie celem jest samo ciało, więc znacznik jest w jego środku.

        var target_marker := Node3D.new()
        target_marker.name = "Target_" + id

        root.add_child(target_marker)
        b["orb"] = target_marker

    else:

        _build_orb(b, spinner, r)
        _build_shards(b, spinner, r)


func _update_atmospheres() -> void:

    for entry in atmo_entries:

        var mat: ShaderMaterial = entry["mat"]
        var node: Node3D = entry["node"]

        var to_sun := (sun_position - node.global_position).normalized()

        mat.set_shader_parameter("sun_dir", to_sun)


func _update_bodies(delta: float) -> void:

    game_time += delta

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]

        # Księżyce krążą wokół swoich planet

        if b["parent"] != "":

            var pos := _compute_body_pos(b, game_time)

            b["pos"] = pos

            var root: Node3D = b["root"]
            root.global_position = pos

        var spinner: Node3D = b["spinner"]
        spinner.rotate_y(float(b["spin"]) * delta)

        if b.has("cloud"):

            var cloud: Node3D = b["cloud"]
            cloud.rotate_y(0.012 * delta)

        # Kula leży na powierzchni (jest dzieckiem obracającego się ciała)

        var orb: Node3D = b["orb"]

        b["orb_pos"] = orb.global_position

        if not b["collected"]:

            orb.visible = true
            orb.scale = Vector3.ONE * (1.0 + 0.12 * sin(game_time * 3.0 + float(i)))

        else:

            orb.visible = false

    _update_atmospheres()


# ============================================================
# BAZA EKSPEDYCYJNA (NA POWIERZCHNI ZIEMI)
# ============================================================

# ============================================================
# TEREN WOKÓŁ PŁYTY: PODJAZDY, ZIEMIA I TRAWA
# ============================================================

func _terrain_y(x: float, z: float) -> float:

    # Wysokość kulistej Ziemi (kolizji) nad punktem (x, z)

    return sqrt(maxf(EARTH_RADIUS * EARTH_RADIUS - x * x - z * z, 1.0)) - EARTH_RADIUS - 0.2


func _create_slab_ramps() -> void:

    # Płyta kończy się nad zakrzywioną Ziemią. Betonowe podjazdy ze wszystkich
    # czterech stron pozwalają bezpiecznie zejść i wrócić na płytę.

    var run := 14.0
    var drop := 4.2
    var length := sqrt(run * run + drop * drop)
    var angle := atan2(drop, run)
    var thickness := 0.8
    var span := SLAB_HALF * 2.0 + run * 2.0

    var ramp_mat := _material(Color(0.30, 0.31, 0.33))
    ramp_mat.roughness = 0.95

    for outward in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:

        var out_dir: Vector3 = outward

        var pivot := Node3D.new()

        pivot.position = out_dir * SLAB_HALF
        pivot.basis = Basis(Vector3.UP, atan2(-out_dir.z, out_dir.x)) * Basis(Vector3.BACK, -angle)

        add_child(pivot)

        var body := StaticBody3D.new()

        body.position = Vector3(length * 0.5, -thickness * 0.5, 0.0)

        pivot.add_child(body)

        var size := Vector3(length, thickness, span)

        _box(body, size, ramp_mat, Vector3.ZERO)

        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()

        shape.size = size
        collision.shape = shape

        body.add_child(collision)


func _grass_density(noise: FastNoiseLite, x: float, z: float) -> float:

    var d := maxf(absf(x), absf(z))
    var inner := SLAB_HALF + 14.0

    if d < inner:
        return 0.0

    # Przy płycie trawy jest więcej, dalej coraz mniej, ale zawsze plamami

    var ring := 1.0 - smoothstep(inner, SLAB_HALF + 300.0, d)
    var n := noise.get_noise_2d(x, z) * 0.5 + 0.5
    var g := smoothstep(0.50, 0.64, n + (ring - 0.5) * 0.32)
    var edge := 1.0 - smoothstep(GRASS_RADIUS * 0.8, GRASS_RADIUS, Vector2(x, z).length())

    return g * edge


func _make_grass_mask() -> PackedByteArray:

    var noise := FastNoiseLite.new()

    noise.seed = 7321
    noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
    noise.frequency = 0.012
    noise.fractal_octaves = 3

    var data := PackedByteArray()
    data.resize(GRASS_MASK_SIZE * GRASS_MASK_SIZE)

    for j in range(GRASS_MASK_SIZE):

        for i in range(GRASS_MASK_SIZE):

            var x := (float(i) / float(GRASS_MASK_SIZE - 1) - 0.5) * GROUND_PATCH_RADIUS * 2.0
            var z := (float(j) / float(GRASS_MASK_SIZE - 1) - 0.5) * GROUND_PATCH_RADIUS * 2.0

            var density := clampf(_grass_density(noise, x, z), 0.0, 1.0)

            data[j * GRASS_MASK_SIZE + i] = int(density * 255.0)

    return data


func _density_at(data: PackedByteArray, x: float, z: float) -> float:

    var u := (x / (GROUND_PATCH_RADIUS * 2.0) + 0.5) * float(GRASS_MASK_SIZE - 1)
    var v := (z / (GROUND_PATCH_RADIUS * 2.0) + 0.5) * float(GRASS_MASK_SIZE - 1)

    var ix := clampi(int(round(u)), 0, GRASS_MASK_SIZE - 1)
    var iy := clampi(int(round(v)), 0, GRASS_MASK_SIZE - 1)

    return float(data[iy * GRASS_MASK_SIZE + ix]) / 255.0


func _make_ground_mesh() -> ArrayMesh:

    # Siatka biegunowa leżąca na kulistej Ziemi (5 cm nad kolizją)

    var rings := 44
    var segs := 80
    var earth_center_y := -EARTH_RADIUS - 0.2

    var verts := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()

    for r in range(rings + 1):

        var d := GROUND_PATCH_RADIUS * float(r) / float(rings)

        for s in range(segs):

            var a := TAU * float(s) / float(segs)
            var x := cos(a) * d
            var z := sin(a) * d
            var y := _terrain_y(x, z) + 0.05

            verts.append(Vector3(x, y, z))
            normals.append(Vector3(x, y - earth_center_y, z).normalized())

    for r in range(rings):

        for s in range(segs):

            var s2 := (s + 1) % segs

            var ia := r * segs + s
            var ib := r * segs + s2
            var ic := (r + 1) * segs + s
            var i_d := (r + 1) * segs + s2

            indices.append_array(PackedInt32Array([ia, ic, ib, ib, ic, i_d]))

    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)

    arrays[Mesh.ARRAY_VERTEX] = verts
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_INDEX] = indices

    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

    return mesh


func _make_tuft_mesh() -> ArrayMesh:

    # Kępka trawy: pięć wygiętych źdźbeł

    var verts := PackedVector3Array()
    var normals := PackedVector3Array()
    var colors := PackedColorArray()

    for k in range(5):

        var a := TAU * float(k) / 5.0 + 0.4
        var dir := Vector3(cos(a), 0.0, sin(a))
        var tang := Vector3(-dir.z, 0.0, dir.x)

        var base := dir * 0.10
        var height := 0.55 + 0.18 * float(k % 3)
        var lean := 0.18 + 0.08 * float(k % 2)
        var tip := base + dir * lean + Vector3(0.0, height, 0.0)
        var half := 0.07

        verts.append(base - tang * half)
        verts.append(base + tang * half)
        verts.append(tip)

        colors.append(Color(0.45, 0.5, 0.4))
        colors.append(Color(0.45, 0.5, 0.4))
        colors.append(Color(1.0, 1.0, 1.0))

        for n in range(3):
            normals.append(Vector3.UP)

    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)

    arrays[Mesh.ARRAY_VERTEX] = verts
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_COLOR] = colors

    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

    return mesh


func _create_ground_patch() -> void:

    var density := _make_grass_mask()

    var image := Image.new()
    image.set_data(GRASS_MASK_SIZE, GRASS_MASK_SIZE, false, Image.FORMAT_R8, density)

    var mask_texture := ImageTexture.create_from_image(image)

    var ground_shader := Shader.new()
    ground_shader.code = GROUND_SHADER

    var ground_material := ShaderMaterial.new()

    ground_material.shader = ground_shader
    ground_material.set_shader_parameter("grass_mask", mask_texture)
    ground_material.set_shader_parameter("patch_size", GROUND_PATCH_RADIUS * 2.0)
    ground_material.set_shader_parameter("fade_radius", GROUND_PATCH_RADIUS)

    var ground := MeshInstance3D.new()

    ground.name = "GroundPatch"
    ground.mesh = _make_ground_mesh()
    ground.material_override = ground_material
    ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    add_child(ground)

    _create_grass(density)


func _create_grass(density: PackedByteArray) -> void:

    var rng := RandomNumberGenerator.new()
    rng.seed = 5150

    var grass_shader := Shader.new()
    grass_shader.code = GRASS_SHADER

    var grass_material := ShaderMaterial.new()
    grass_material.shader = grass_shader

    var tuft := _make_tuft_mesh()
    tuft.surface_set_material(0, grass_material)

    var cells := int(ceil(GRASS_RADIUS / GRASS_CHUNK))
    var steps := int(GRASS_CHUNK / GRASS_SPACING)

    for cx in range(-cells, cells):

        for cz in range(-cells, cells):

            var x0 := float(cx) * GRASS_CHUNK
            var z0 := float(cz) * GRASS_CHUNK
            var center := Vector3(x0 + GRASS_CHUNK * 0.5, 0.0, z0 + GRASS_CHUNK * 0.5)

            var transforms: Array[Transform3D] = []
            var colors: Array[Color] = []

            for a in range(steps):

                for b in range(steps):

                    var x := x0 + (float(a) + rng.randf()) * GRASS_SPACING
                    var z := z0 + (float(b) + rng.randf()) * GRASS_SPACING

                    var chance := _density_at(density, x, z)

                    if chance < 0.05 or rng.randf() > chance:
                        continue

                    var normal := Vector3(x, _terrain_y(x, z) + EARTH_RADIUS + 0.2, z).normalized()

                    var tilt := Basis(Quaternion(Vector3.UP, normal))
                    var spin := Basis(Vector3.UP, rng.randf_range(0.0, TAU))

                    var width := rng.randf_range(0.8, 1.4)
                    var height := rng.randf_range(0.8, 1.7)

                    var tuft_basis := tilt * spin * Basis.from_scale(Vector3(width, height, width))
                    var origin := Vector3(x - center.x, _terrain_y(x, z) + 0.03, z - center.z)

                    var shade := rng.randf()
                    var tint := Color(0.20 + 0.18 * shade, 0.45 + 0.27 * shade, 0.09 + 0.06 * shade)

                    if rng.randf() < 0.15:
                        tint = tint.lerp(Color(0.62, 0.55, 0.20), 0.6)

                    transforms.append(Transform3D(tuft_basis, origin))
                    colors.append(tint)

            if transforms.is_empty():
                continue

            var multi := MultiMesh.new()

            multi.transform_format = MultiMesh.TRANSFORM_3D
            multi.use_colors = true
            multi.mesh = tuft
            multi.instance_count = transforms.size()

            for n in range(transforms.size()):

                multi.set_instance_transform(n, transforms[n])
                multi.set_instance_color(n, colors[n])

            var instance := MultiMeshInstance3D.new()

            instance.multimesh = multi
            instance.position = center
            instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            instance.visibility_range_end = GRASS_VIEW

            add_child(instance)


func _create_base() -> void:

    # Podłoga bazy: góra na y = 0. Pod spodem jest kulista Ziemia.

    var floor_body := StaticBody3D.new()
    floor_body.name = "BaseGround"

    add_child(floor_body)

    var floor_mesh := BoxMesh.new()
    floor_mesh.size = Vector3(120, 4, 120)

    var slab_side_mat := _material(Color(0.30, 0.31, 0.33))
    slab_side_mat.roughness = 0.95

    _add_mesh(floor_body, floor_mesh, slab_side_mat, Vector3(0, -2, 0))

    # Wierzch płyty: beton ze szwami i żółtą linią przy krawędzi

    var slab_shader := Shader.new()
    slab_shader.code = SLAB_SHADER

    var slab_top_mat := ShaderMaterial.new()
    slab_top_mat.shader = slab_shader

    var slab_top_mesh := PlaneMesh.new()
    slab_top_mesh.size = Vector2(SLAB_HALF * 2.0, SLAB_HALF * 2.0)

    var slab_top := _add_mesh(floor_body, slab_top_mesh, slab_top_mat, Vector3(0, 0.01, 0))
    slab_top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()

    floor_shape.size = Vector3(120, 4, 120)

    floor_collision.shape = floor_shape
    floor_collision.position = Vector3(0, -2, 0)

    floor_body.add_child(floor_collision)

    _create_slab_ramps()
    _create_ground_patch()

    # Platforma startowa

    _cylinder(self, 7.0, 0.5, metal_mat, Vector3(0, 0.1, 0))
    _cylinder(self, 5.5, 0.15, dark_mat, Vector3(0, 0.43, 0))

    for i in range(8):

        var angle := TAU * float(i) / 8.0

        var line_pos := Vector3(
            cos(angle) * 5.8,
            0.53,
            sin(angle) * 5.8
        )

        _box(
            self,
            Vector3(1.2, 0.025, 0.12),
            yellow_mat,
            line_pos,
            Vector3(0, -rad_to_deg(angle), 0)
        )

    # Budynek bazy (z kolizją)

    _solid_box(Vector3(12, 4, 8), blue_mat, Vector3(-15, 2, -10))

    _box(
        self,
        Vector3(12.5, 0.35, 8.5),
        metal_mat,
        Vector3(-15, 4.1, -10)
    )

    for i in range(4):

        _box(
            self,
            Vector3(1.7, 1.4, 0.12),
            glass_mat,
            Vector3(-19 + i * 2.6, 2.6, -5.93)
        )

    _box(self, Vector3(2, 2.5, 0.15), dark_mat, Vector3(-15, 1.25, -5.8))

    # Antena

    _cylinder(self, 0.08, 5, metal_mat, Vector3(-18, 6.6, -10))
    _sphere(self, 0.25, orange_mat, Vector3(-18, 9.2, -10))

    # Lampy

    for i in range(4):

        _sphere(
            self,
            0.25,
            yellow_mat,
            Vector3(-20 + i * 3.3, 4.5, -5.5)
        )

    # Nazwa bazy

    var base_sign := Label3D.new()

    base_sign.text = "EXPEDITIONERS BASE"
    base_sign.font_size = 64
    base_sign.position = Vector3(-15, 6, -5)
    base_sign.pixel_size = 0.01
    base_sign.modulate = Color(0.3, 0.8, 1.0)

    add_child(base_sign)


# ============================================================
# RAKIETA ROU-01
# ============================================================

func _create_rocket() -> void:

    rocket = Node3D.new()
    rocket.name = "ROU_01"

    rocket.position = Vector3.ZERO

    add_child(rocket)

    var body_mesh := CylinderMesh.new()

    body_mesh.top_radius = 0.85
    body_mesh.bottom_radius = 0.85
    body_mesh.height = 7.0
    body_mesh.radial_segments = 48

    _add_mesh(rocket, body_mesh, ship_hull_mat, Vector3(0, 3.5, 0))

    var nose_mesh := CylinderMesh.new()

    nose_mesh.top_radius = 0.0
    nose_mesh.bottom_radius = 0.85
    nose_mesh.height = 2.0
    nose_mesh.radial_segments = 48

    _add_mesh(rocket, nose_mesh, ship_accent_mat, Vector3(0, 8, 0))

    _cylinder(rocket, 0.9, 0.35, metal_mat, Vector3(0, 0.5, 0))

    for i in range(3):

        _sphere(
            rocket,
            0.25,
            glass_mat,
            Vector3(0, 5.7 - i * 1.4, -0.82)
        )

    for i in range(4):

        var angle := TAU * float(i) / 4.0

        _box(
            rocket,
            Vector3(0.18, 2.1, 1.5),
            ship_accent_mat,
            Vector3(
                cos(angle) * 0.85,
                1.1,
                sin(angle) * 0.85
            ),
            Vector3(0, -rad_to_deg(angle), 0)
        )

    # Dopalacze (widoczne tylko na ROU-03)

    ship_boosters = Node3D.new()
    ship_boosters.visible = false

    rocket.add_child(ship_boosters)

    var booster_cone := CylinderMesh.new()

    booster_cone.top_radius = 0.0
    booster_cone.bottom_radius = 0.32
    booster_cone.height = 1.0

    for i in range(4):

        var booster_angle := TAU * (float(i) + 0.5) / 4.0
        var bx := cos(booster_angle) * 1.2
        var bz := sin(booster_angle) * 1.2

        _cylinder(ship_boosters, 0.3, 4.5, metal_mat, Vector3(bx, 2.4, bz))
        _add_mesh(ship_boosters, booster_cone, ship_accent_mat, Vector3(bx, 5.15, bz))
        _cylinder(ship_boosters, 0.22, 0.3, dark_mat, Vector3(bx, 0.0, bz))

    _cylinder(rocket, 0.55, 0.5, dark_mat, Vector3(0, 0.05, 0))

    var flame_mesh := CylinderMesh.new()

    flame_mesh.top_radius = 0.12
    flame_mesh.bottom_radius = 0.65
    flame_mesh.height = 2.4
    flame_mesh.radial_segments = 24

    rocket_flame = _add_mesh(rocket, flame_mesh, orange_mat, Vector3(0, -1.4, 0))

    var inner_mesh := CylinderMesh.new()

    inner_mesh.top_radius = 0.06
    inner_mesh.bottom_radius = 0.32
    inner_mesh.height = 1.8

    rocket_flame_inner = _add_mesh(rocket, inner_mesh, yellow_mat, Vector3(0, -1.15, 0))

    rocket_flame.visible = false
    rocket_flame_inner.visible = false

    rocket_light = OmniLight3D.new()
    rocket_light.position = Vector3(0, -2.0, 0)
    rocket_light.light_color = Color(1.0, 0.5, 0.15)
    rocket_light.light_energy = 4.0
    rocket_light.omni_range = 30.0
    rocket_light.visible = false

    rocket.add_child(rocket_light)

    _create_exhaust()

    rocket_name_label = Label3D.new()

    rocket_name_label.text = "ROU-01"
    rocket_name_label.font_size = 48
    rocket_name_label.position = Vector3(0, 4.3, -0.88)
    rocket_name_label.pixel_size = 0.01
    rocket_name_label.modulate = Color(0.05, 0.15, 0.35)

    rocket.add_child(rocket_name_label)

    # Wszystkie części kadłuba trafiają do jednej grupy (UFO ją ukrywa)

    rocket_hull_group = Node3D.new()
    rocket_hull_group.name = "Hull"

    rocket.add_child(rocket_hull_group)

    for child in rocket.get_children():

        if (
            child == rocket_hull_group
            or child == rocket_flame
            or child == rocket_flame_inner
            or child == rocket_light
            or child == exhaust
            or child == rocket_name_label
        ):
            continue

        child.reparent(rocket_hull_group)


func _create_exhaust() -> void:

    exhaust = GPUParticles3D.new()

    exhaust.amount = 140
    exhaust.lifetime = 1.8
    exhaust.local_coords = false
    exhaust.emitting = false
    exhaust.position = Vector3(0, -1.8, 0)

    var process := ParticleProcessMaterial.new()

    process.direction = Vector3(0, -1, 0)
    process.spread = 14.0
    process.initial_velocity_min = 7.0
    process.initial_velocity_max = 13.0
    process.gravity = Vector3.ZERO
    process.scale_min = 0.6
    process.scale_max = 1.5

    var gradient := Gradient.new()
    gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
    gradient.colors = PackedColorArray([
        Color(1.0, 0.85, 0.3, 1.0),
        Color(1.0, 0.3, 0.05, 0.8),
        Color(0.25, 0.25, 0.28, 0.0)
    ])

    var gradient_tex := GradientTexture1D.new()
    gradient_tex.gradient = gradient

    process.color_ramp = gradient_tex

    exhaust.process_material = process

    var particle_mat := StandardMaterial3D.new()

    particle_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    particle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    particle_mat.vertex_color_use_as_albedo = true

    var particle_mesh := SphereMesh.new()

    particle_mesh.radius = 0.35
    particle_mesh.height = 0.7
    particle_mesh.radial_segments = 8
    particle_mesh.rings = 4
    particle_mesh.material = particle_mat

    exhaust.draw_pass_1 = particle_mesh

    rocket.add_child(exhaust)


func _set_engine(power: float) -> void:

    var on := power > 0.02

    engine_power_now = power

    rocket_flame.visible = on and not ship_is_ufo
    rocket_flame_inner.visible = on and not ship_is_ufo
    rocket_light.visible = on
    exhaust.emitting = on and not ship_is_ufo

    if on:

        var flicker := 1.0 + absf(sin(game_time * 15.0)) * 0.4
        var size := (0.5 + power * 0.9) * flicker * flame_scale

        rocket_flame.scale = Vector3.ONE * size
        rocket_flame_inner.scale = Vector3.ONE * size * 0.8

        rocket_light.light_energy = 2.0 + power * 3.0 + randf()


func _ship_center() -> Vector3:

    return rocket.global_position + rocket.global_basis.y * 4.0


# ============================================================
# WIELKI STOJAK NA MINIATURY (ZNOWU PUSTY - KULE ZBIERASZ SAM)
# ============================================================

func _row_layout(row: Array[int], gap: float) -> Dictionary:

    var xs: Array[float] = []
    var cursor := 0.0
    var last_extent := 0.0

    for k in range(row.size()):

        var b: Dictionary = bodies[row[k]]
        var mr: float = b["mini"]

        var extra := 0.0

        if b.get("rings", false):
            extra = mr * 1.2

        if k == 0:

            cursor = mr + extra

        else:

            var prev: Dictionary = bodies[row[k - 1]]
            var prev_r: float = prev["mini"]

            var prev_extra := 0.0

            if prev.get("rings", false):
                prev_extra = prev_r * 1.2

            cursor += prev_r + prev_extra + mr + extra + gap

        xs.append(cursor)
        last_extent = mr + extra

    return {"xs": xs, "total": cursor + last_extent}


func _build_slot(
    i: int,
    stagger: int,
    local_x: float,
    base_y: float,
    ped_h: float,
    z: float,
    solid: bool,
    stand_root: Node3D
) -> void:

    var b: Dictionary = bodies[i]
    var mr: float = b["mini"]

    var ped_r := clampf(mr * 0.35, 0.18, 0.9)
    var ped_center := Vector3(local_x, base_y + ped_h / 2.0, z)

    if solid:
        _solid_cylinder(ped_r, ped_h, metal_mat, STAND_CENTER + ped_center)
    else:
        _cylinder(stand_root, ped_r, ped_h, metal_mat, ped_center)

    _cylinder(
        stand_root,
        ped_r * 1.7,
        0.12,
        metal_mat,
        Vector3(local_x, base_y + ped_h + 0.06, z)
    )

    var center_y := base_y + ped_h + 0.12 + mr * 0.92
    var slot_local := Vector3(local_x, center_y, z)

    b["slot_pos"] = STAND_CENTER + slot_local

    # Przezroczysty "duch" pokazuje, że miejsce czeka na kulę

    var ghost_mat := StandardMaterial3D.new()

    ghost_mat.albedo_color = Color(0.4, 0.8, 1.0, 0.1)
    ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

    var ghost_mesh := SphereMesh.new()

    ghost_mesh.radius = mr
    ghost_mesh.height = mr * 2.0
    ghost_mesh.radial_segments = 24
    ghost_mesh.rings = 12

    var ghost := _add_mesh(stand_root, ghost_mesh, ghost_mat, slot_local)
    ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    b["ghost"] = ghost

    # Miniatura (ukryta do czasu postawienia kuli)

    var mini_root := Node3D.new()
    mini_root.position = slot_local
    mini_root.visible = false

    stand_root.add_child(mini_root)

    var tilt := Node3D.new()
    tilt.rotation_degrees.z = float(b["tilt"])

    mini_root.add_child(tilt)

    var spinner := Node3D.new()

    tilt.add_child(spinner)

    var mini_mesh := SphereMesh.new()

    mini_mesh.radius = mr
    mini_mesh.height = mr * 2.0
    mini_mesh.radial_segments = 48
    mini_mesh.rings = 24

    _add_mesh(spinner, mini_mesh, _make_planet_material(b, mr), Vector3.ZERO)

    if b.has("atmo"):

        var atmo_color: Color = b["atmo"]

        _add_atmosphere(
            tilt,
            mr * float(b["atmo_scale"]),
            atmo_color,
            float(b["atmo_power"]),
            float(b["atmo_int"]) * 0.8,
            b.get("atmo_day", true),
            mini_root
        )

    if b.get("rings", false):
        _add_rings(tilt, mr)

    b["mini_root"] = mini_root
    b["mini_spinner"] = spinner

    # Tabliczka

    var label := Label3D.new()

    label.text = "???"
    label.font_size = 56
    label.pixel_size = 0.008
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = Color(0.5, 0.55, 0.6)
    label.outline_size = 10
    label.position = slot_local + Vector3(0, mr + 0.8 + float(stagger % 2) * 0.8, 0)

    stand_root.add_child(label)

    b["label"] = label


func _create_stand() -> void:

    var top_row: Array[int] = []
    var moon_row: Array[int] = []

    for i in range(bodies.size()):

        var kind: String = bodies[i]["kind"]

        if kind == "moon":
            moon_row.append(i)
        else:
            top_row.append(i)

    var top_layout := _row_layout(top_row, 2.2)
    var moon_layout := _row_layout(moon_row, 1.1)

    var top_total: float = top_layout["total"]
    var moon_total: float = moon_layout["total"]

    var width := maxf(top_total, moon_total) + 10.0

    stand_half = width / 2.0

    var stand_root := Node3D.new()
    stand_root.name = "SolarSystemStand"
    stand_root.position = STAND_CENTER

    add_child(stand_root)

    var cyan_mat := _material(Color(0.2, 0.8, 1.0), true)

    # Platforma, podświetlenie, tylna ściana

    _box(stand_root, Vector3(width + 2.0, 0.1, 12.0), dark_mat, Vector3(0, 0.05, 1.0))
    _box(stand_root, Vector3(width, 0.05, 0.15), cyan_mat, Vector3(0, 0.12, -4.8))
    _box(stand_root, Vector3(width, 15.0, 0.4), dark_mat, Vector3(0, 7.5, 5.2))
    _box(stand_root, Vector3(width, 0.08, 0.1), cyan_mat, Vector3(0, 3.0, 4.95))
    _box(stand_root, Vector3(width, 0.08, 0.1), cyan_mat, Vector3(0, 11.0, 4.95))

    # Półka na księżyce (piętro wyżej)

    _box(stand_root, Vector3(width, 0.3, 6.0), metal_mat, Vector3(0, 7.25, 2.2))
    _box(stand_root, Vector3(width, 0.06, 0.12), cyan_mat, Vector3(0, 7.4, -0.75))

    # Ogromne filary (z kolizją) i belka górna

    for side in [-1.0, 1.0]:

        var pillar_x: float = side * (stand_half + 1.0)

        _solid_box(
            Vector3(1.4, 16.0, 1.4),
            metal_mat,
            STAND_CENTER + Vector3(pillar_x, 8.0, 4.5)
        )

    _box(stand_root, Vector3(width + 4.0, 1.3, 1.6), metal_mat, Vector3(0, 16.0, 4.5))

    var title := Label3D.new()

    title.text = "UKŁAD SŁONECZNY - ZBIERAJ KULE I STAWIAJ JE TUTAJ"
    title.font_size = 120
    title.pixel_size = 0.02
    title.modulate = Color(0.3, 0.8, 1.0)
    title.outline_size = 16
    title.position = Vector3(0, 16.0, 3.6)
    title.rotation_degrees = Vector3(0, 180, 0)

    stand_root.add_child(title)

    # Światła

    for k in range(6):

        var light_x := lerpf(-stand_half, stand_half, float(k) / 5.0)

        for light_y in [5.0, 13.0]:

            var light := OmniLight3D.new()

            light.position = Vector3(light_x, light_y, -1.5)
            light.light_color = Color(1.0, 0.95, 0.85)
            light.light_energy = 1.5
            light.omni_range = 18.0

            stand_root.add_child(light)

    # Miejsca na kule: dolny rząd = Słońce, planety, planety karłowate

    var top_xs: Array = top_layout["xs"]

    for k in range(top_row.size()):

        _build_slot(
            top_row[k], k,
            float(top_xs[k]) - top_total / 2.0,
            0.0, 1.3, 0.0, true, stand_root
        )

    # Górny rząd (półka) = księżyce

    var moon_xs: Array = moon_layout["xs"]

    for k in range(moon_row.size()):

        _build_slot(
            moon_row[k], k,
            float(moon_xs[k]) - moon_total / 2.0,
            7.4, 0.8, 1.5, false, stand_root
        )


# ============================================================
# KAPITAN ADAM (NPC)
# ============================================================

func _create_captain() -> void:

    captain = Node3D.new()
    captain.name = "KapitanAdam"
    captain.position = CAPTAIN_POSITION

    add_child(captain)

    var suit_mat := _material(Color(0.8, 0.42, 0.05))
    var cap_mat := _material(Color(0.03, 0.08, 0.22))
    var skin_mat := _material(Color(0.86, 0.66, 0.52))
    var beard_mat := _material(Color(0.78, 0.78, 0.8))
    var gold_mat := _material(Color(0.9, 0.7, 0.15))

    var body := StaticBody3D.new()
    captain.add_child(body)

    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()

    capsule.radius = 0.4
    capsule.height = 1.8

    collision.shape = capsule
    collision.position.y = 0.9

    body.add_child(collision)

    var torso_mesh := CapsuleMesh.new()

    torso_mesh.radius = 0.4
    torso_mesh.height = 1.15

    _add_mesh(captain, torso_mesh, suit_mat, Vector3(0, 1.15, 0))

    _box(captain, Vector3(0.82, 0.12, 0.5), dark_mat, Vector3(0, 0.8, 0))
    _sphere(captain, 0.08, gold_mat, Vector3(0.2, 1.45, -0.4))

    _sphere(captain, 0.3, skin_mat, Vector3(0, 1.95, 0))

    _sphere(captain, 0.04, dark_mat, Vector3(-0.11, 2.0, -0.27))
    _sphere(captain, 0.04, dark_mat, Vector3(0.11, 2.0, -0.27))
    _sphere(captain, 0.05, skin_mat, Vector3(0, 1.93, -0.3))

    _box(captain, Vector3(0.38, 0.22, 0.18), beard_mat, Vector3(0, 1.76, -0.2))
    _box(captain, Vector3(0.24, 0.05, 0.06), beard_mat, Vector3(0, 1.88, -0.29))

    _cylinder(captain, 0.31, 0.14, cap_mat, Vector3(0, 2.2, 0))
    _box(captain, Vector3(0.5, 0.03, 0.28), cap_mat, Vector3(0, 2.13, -0.3))
    _sphere(captain, 0.05, gold_mat, Vector3(0, 2.2, -0.31))

    _box(captain, Vector3(0.3, 0.06, 0.3), gold_mat, Vector3(-0.42, 1.68, 0))
    _box(captain, Vector3(0.3, 0.06, 0.3), gold_mat, Vector3(0.42, 1.68, 0))

    for i in range(2):

        var side := -1.0 if i == 0 else 1.0

        var arm := Node3D.new()
        arm.position = Vector3(side * 0.52, 1.65, 0)

        captain.add_child(arm)

        _box(arm, Vector3(0.22, 0.85, 0.22), suit_mat, Vector3(0, -0.4, 0))
        _sphere(arm, 0.13, skin_mat, Vector3(0, -0.87, 0))

        captain_arms.append(arm)

    for i in range(2):

        var side := -1.0 if i == 0 else 1.0

        var leg := Node3D.new()
        leg.position = Vector3(side * 0.2, 0.75, 0)

        captain.add_child(leg)

        _box(leg, Vector3(0.27, 0.65, 0.3), blue_mat, Vector3(0, -0.33, 0))
        _box(leg, Vector3(0.3, 0.18, 0.42), dark_mat, Vector3(0, -0.66, -0.05))

    var name_label := Label3D.new()

    name_label.text = "KAPITAN ADAM"
    name_label.font_size = 56
    name_label.pixel_size = 0.006
    name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    name_label.modulate = Color(1.0, 0.85, 0.3)
    name_label.outline_size = 10
    name_label.position = Vector3(0, 2.75, 0)

    captain.add_child(name_label)


# ============================================================
# ASTRONAUTA
# ============================================================

func _create_player() -> void:

    player = CharacterBody3D.new()
    player.name = "PlayerAstronaut"

    player.position = Vector3(-5, 0, 0)

    add_child(player)

    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()

    capsule.radius = 0.38
    capsule.height = 1.8

    collision.shape = capsule
    collision.position.y = 0.9

    player.add_child(collision)

    var torso_mesh := CapsuleMesh.new()

    torso_mesh.radius = 0.4
    torso_mesh.height = 1.15

    _add_mesh(player, torso_mesh, white_mat, Vector3(0, 1.15, 0))

    _box(player, Vector3(0.65, 0.9, 0.35), blue_mat, Vector3(0, 1.2, 0.35))

    _sphere(player, 0.42, white_mat, Vector3(0, 2.0, 0))
    _sphere(player, 0.3, glass_mat, Vector3(0, 2.03, -0.28))

    for i in range(2):

        var side := -1.0 if i == 0 else 1.0

        var arm := Node3D.new()
        arm.position = Vector3(side * 0.52, 1.65, 0)

        player.add_child(arm)

        _box(arm, Vector3(0.22, 0.85, 0.22), white_mat, Vector3(0, -0.4, 0))
        _sphere(arm, 0.16, dark_mat, Vector3(0, -0.87, 0))

        arms.append(arm)

    for i in range(2):

        var side := -1.0 if i == 0 else 1.0

        var leg := Node3D.new()
        leg.position = Vector3(side * 0.2, 0.75, 0)

        player.add_child(leg)

        _box(leg, Vector3(0.27, 0.65, 0.3), blue_mat, Vector3(0, -0.33, 0))
        _box(leg, Vector3(0.3, 0.18, 0.42), dark_mat, Vector3(0, -0.66, -0.05))

        legs.append(leg)

    _sphere(player, 0.12, yellow_mat, Vector3(0, 1.35, -0.405))


# ============================================================
# KAMERY
# ============================================================

func _create_cameras() -> void:

    camera_pivot = Node3D.new()
    camera_pivot.name = "CameraPivot"

    add_child(camera_pivot)

    camera = Camera3D.new()
    camera.name = "MainCamera"

    camera.position = Vector3(0, 2.0, 7.0)

    camera.fov = 75.0
    camera.near = 0.3
    camera.far = CAMERA_FAR

    camera.rotation.x = camera_pitch
    camera.current = true

    camera_pivot.add_child(camera)

    ship_camera = Camera3D.new()
    ship_camera.name = "ShipCamera"

    ship_camera.fov = 68.0
    ship_camera.near = 0.5
    ship_camera.far = CAMERA_FAR

    add_child(ship_camera)

    _update_camera()


func _update_camera() -> void:

    if player == null:
        return

    if state != State.IDLE and state != State.COUNTDOWN and state != State.SURFACE:
        return

    camera_pivot.global_position = (
        player.global_position + Vector3(0, 1.3, 0)
    )

    _update_interior_camera()


func _player_in_workshop() -> bool:

    var p := player.global_position

    return (
        absf(p.x - WORKSHOP_POSITION.x) < WORKSHOP_SIZE.x * 0.5 - 0.2
        and absf(p.z - WORKSHOP_POSITION.z) < WORKSHOP_SIZE.z * 0.5 - 0.2
    )


func _update_interior_camera() -> void:

    # We wnętrzu kamera jest bliżej i nie wychodzi poza ściany ani dach

    if camera == null:
        return

    var inside := _player_in_workshop()

    var target := Vector3(0, 2.0, 7.0)

    if inside:
        target = Vector3(0, 1.0, 3.4)

    var blend := 1.0 - exp(-9.0 * get_process_delta_time())

    camera.position = camera.position.lerp(target, blend)

    if not inside:
        return

    var half := WORKSHOP_SIZE * 0.5
    var wp := camera.global_position

    wp.x = clampf(wp.x, WORKSHOP_POSITION.x - half.x + 0.5, WORKSHOP_POSITION.x + half.x - 0.5)
    wp.z = clampf(wp.z, WORKSHOP_POSITION.z - half.z + 0.5, WORKSHOP_POSITION.z + half.z - 0.5)
    wp.y = clampf(wp.y, 0.4, WORKSHOP_SIZE.y - 0.35)

    camera.global_position = wp


# ============================================================
# INTERFEJS GRY
# ============================================================

func _make_label(
    canvas: CanvasLayer,
    pos: Vector2,
    font_size: int,
    color: Color,
    text: String
) -> Label:

    var label := Label.new()

    label.position = pos
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
    label.add_theme_constant_override("outline_size", 4)
    label.text = text

    canvas.add_child(label)

    return label


func _create_interface() -> void:

    var canvas := CanvasLayer.new()
    canvas.name = "GameInterface"

    add_child(canvas)

    mission_label = _make_label(
        canvas, Vector2(25, 20), 23,
        Color(0.3, 0.8, 1.0),
        "REALITIES OF UNIVERSE - SPACE SIMULATOR"
    )

    info_label = _make_label(
        canvas, Vector2(25, 65), 17,
        Color.WHITE,
        "H - POMOC (sterowanie, misje, cele)"
    )

    status_label = _make_label(
        canvas, Vector2(25, 105), 19,
        Color(0.4, 1.0, 0.55),
        "STATUS: PORZUĆ BAZĘ I ZBIERZ WSZYSTKIE KULE"
    )

    # Licznik w prawym górnym rogu

    counter_label = Label.new()

    counter_label.add_theme_font_size_override("font_size", 21)
    counter_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
    counter_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
    counter_label.add_theme_constant_override("outline_size", 4)
    counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    counter_label.text = "KULE: 0/0"

    canvas.add_child(counter_label)

    counter_label.set_anchors_and_offsets_preset(
        Control.PRESET_TOP_RIGHT,
        Control.PRESET_MODE_MINSIZE,
        25
    )

    counter_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN

    # Górne napisy znikają. Zostaje tylko ładna karta: statek i liczba kul.

    mission_label.visible = false
    counter_label.visible = false

    _create_hud_card(canvas)

    # Status i podpowiedzi: wyśrodkowane na dole ekranu

    status_label.custom_minimum_size = Vector2(1100, 0)
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 26)
    status_label.add_theme_color_override("font_color", Color(0.75, 1.0, 0.85))
    status_label.add_theme_color_override("font_outline_color", Color(0.0, 0.05, 0.1, 0.95))
    status_label.add_theme_constant_override("outline_size", 9)
    status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

    status_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 88)

    status_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
    status_label.grow_vertical = Control.GROW_DIRECTION_BEGIN

    info_label.custom_minimum_size = Vector2(1100, 0)
    info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info_label.add_theme_font_size_override("font_size", 17)
    info_label.add_theme_color_override("font_color", Color(0.78, 0.88, 1.0, 0.9))
    info_label.add_theme_color_override("font_outline_color", Color(0.0, 0.05, 0.1, 0.95))
    info_label.add_theme_constant_override("outline_size", 6)
    info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

    info_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 58)

    info_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
    info_label.grow_vertical = Control.GROW_DIRECTION_BEGIN

    # Celownik

    crosshair = Label.new()

    crosshair.text = "+"
    crosshair.add_theme_font_size_override("font_size", 25)
    crosshair.add_theme_color_override("font_color", Color.WHITE)
    crosshair.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE

    canvas.add_child(crosshair)

    # Duży napis odliczania

    center_label = Label.new()

    center_label.text = ""
    center_label.add_theme_font_size_override("font_size", 110)
    center_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
    center_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    center_label.add_theme_constant_override("outline_size", 10)
    center_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    center_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    center_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

    canvas.add_child(center_label)

    # Powiadomienie o zebraniu kuli (góra, środek)

    toast_label = Label.new()

    toast_label.add_theme_font_size_override("font_size", 22)
    toast_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
    toast_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    toast_label.add_theme_constant_override("outline_size", 6)
    toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    toast_label.custom_minimum_size = Vector2(900, 0)
    toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    toast_label.visible = false

    canvas.add_child(toast_label)

    toast_label.set_anchors_and_offsets_preset(
        Control.PRESET_CENTER_TOP,
        Control.PRESET_MODE_MINSIZE,
        90
    )

    toast_label.grow_horizontal = Control.GROW_DIRECTION_BOTH

    # Znacznik celu na ekranie

    marker_label = Label.new()

    marker_label.add_theme_font_size_override("font_size", 18)
    marker_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
    marker_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    marker_label.add_theme_constant_override("outline_size", 5)
    marker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    marker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    marker_label.visible = false

    canvas.add_child(marker_label)

    # Ściąga sterowania w locie

    controls_label = Label.new()

    controls_label.text = "H - STEROWANIE, MISJE I CELE   |   TAB - NASTĘPNY CEL   |   L - LĄDOWANIE   |   B - POWRÓT DO BAZY"
    controls_label.add_theme_font_size_override("font_size", 16)
    controls_label.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
    controls_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
    controls_label.add_theme_constant_override("outline_size", 4)
    controls_label.visible = false

    canvas.add_child(controls_label)

    controls_label.set_anchors_and_offsets_preset(
        Control.PRESET_BOTTOM_LEFT,
        Control.PRESET_MODE_MINSIZE,
        25
    )

    controls_label.grow_vertical = Control.GROW_DIRECTION_BEGIN

    # Zysk z odłamków (dół ekranu)

    gain_label = Label.new()

    gain_label.add_theme_font_size_override("font_size", 26)
    gain_label.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
    gain_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    gain_label.add_theme_constant_override("outline_size", 6)
    gain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    gain_label.custom_minimum_size = Vector2(600, 0)
    gain_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    gain_label.visible = false

    canvas.add_child(gain_label)

    gain_label.set_anchors_and_offsets_preset(
        Control.PRESET_CENTER_BOTTOM,
        Control.PRESET_MODE_MINSIZE,
        160
    )

    gain_label.grow_horizontal = Control.GROW_DIRECTION_BOTH

    # Podpowiedź lądowania (dół ekranu)

    land_label = Label.new()

    land_label.add_theme_font_size_override("font_size", 24)
    land_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
    land_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    land_label.add_theme_constant_override("outline_size", 6)
    land_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    land_label.custom_minimum_size = Vector2(800, 0)
    land_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    land_label.visible = false

    canvas.add_child(land_label)

    land_label.set_anchors_and_offsets_preset(
        Control.PRESET_CENTER_BOTTOM,
        Control.PRESET_MODE_MINSIZE,
        230
    )

    land_label.grow_horizontal = Control.GROW_DIRECTION_BOTH

    # Przyciemnienie ekranu (powrót do bazy)

    var fade_canvas := CanvasLayer.new()
    fade_canvas.layer = 10

    add_child(fade_canvas)

    fade_rect = ColorRect.new()

    fade_rect.color = Color(0, 0, 0, 0)
    fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

    fade_canvas.add_child(fade_rect)


func _create_dialogue_ui() -> void:

    var canvas := CanvasLayer.new()
    canvas.name = "DialogueInterface"
    canvas.layer = 5

    add_child(canvas)

    dialogue_panel = PanelContainer.new()

    var style := StyleBoxFlat.new()

    style.bg_color = Color(0.02, 0.05, 0.12, 0.88)
    style.border_color = Color(0.3, 0.8, 1.0)
    style.set_border_width_all(2)
    style.set_corner_radius_all(10)
    style.set_content_margin_all(18)

    dialogue_panel.add_theme_stylebox_override("panel", style)
    dialogue_panel.custom_minimum_size = Vector2(0, 150)
    dialogue_panel.visible = false

    canvas.add_child(dialogue_panel)

    dialogue_panel.set_anchors_and_offsets_preset(
        Control.PRESET_BOTTOM_WIDE,
        Control.PRESET_MODE_MINSIZE,
        30
    )

    dialogue_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN

    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 8)

    dialogue_panel.add_child(box)

    dialogue_name = Label.new()
    dialogue_name.add_theme_font_size_override("font_size", 22)
    dialogue_name.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))

    box.add_child(dialogue_name)

    dialogue_text = Label.new()
    dialogue_text.add_theme_font_size_override("font_size", 21)
    dialogue_text.add_theme_color_override("font_color", Color.WHITE)
    dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    dialogue_text.size_flags_vertical = Control.SIZE_EXPAND_FILL

    box.add_child(dialogue_text)

    dialogue_hint = Label.new()
    dialogue_hint.add_theme_font_size_override("font_size", 15)
    dialogue_hint.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
    dialogue_hint.text = "E / LPM - dalej  |  Q - zakończ rozmowę"

    box.add_child(dialogue_hint)


# ============================================================
# GWIAZDY (PODĄŻAJĄ ZA KAMERĄ, WIĘC SĄ NIESKOŃCZENIE DALEKO)
# ============================================================

func _create_stars() -> void:

    star_material = StandardMaterial3D.new()

    star_material.albedo_color = Color(1.0, 1.0, 1.0)
    star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

    var star_mesh := SphereMesh.new()

    star_mesh.radius = 1.0
    star_mesh.height = 2.0
    star_mesh.radial_segments = 6
    star_mesh.rings = 3
    star_mesh.material = star_material

    var multi := MultiMesh.new()

    multi.transform_format = MultiMesh.TRANSFORM_3D
    multi.mesh = star_mesh
    multi.instance_count = STAR_COUNT

    var band_tilt := Basis(Vector3.RIGHT, 0.9)

    for i in range(STAR_COUNT):

        var direction := Vector3.ZERO

        if randf() < 0.45:

            # Pas Drogi Mlecznej: gwiazdy skupione przy wielkim kole

            direction = Vector3(
                randf_range(-1.0, 1.0),
                randf_range(-1.0, 1.0) * 0.12,
                randf_range(-1.0, 1.0)
            ).normalized()

            direction = band_tilt * direction

        else:

            direction = Vector3(
                randf_range(-1.0, 1.0),
                randf_range(-1.0, 1.0),
                randf_range(-1.0, 1.0)
            ).normalized()

        var star_size := randf_range(400.0, 1100.0)

        if randf() < 0.02:
            star_size *= 2.5

        var star_transform := Transform3D(
            Basis().scaled(Vector3.ONE * star_size),
            direction * STAR_DISTANCE
        )

        multi.set_instance_transform(i, star_transform)

    stars = MultiMeshInstance3D.new()

    stars.name = "Stars"
    stars.multimesh = multi
    stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    add_child(stars)


# ============================================================
# POMOCNICZE
# ============================================================

# ============================================================
# REALNA SKALA ODLEGŁOŚCI (betametr: 1 Bm = 1000 km)
# Świat gry jest skompresowany, więc zmieniamy tylko to, co widzisz na ekranie.
# Odległości i prędkości są przeliczane tym samym współczynnikiem,
# dzięki czemu czas lotu pozostaje taki sam jak wcześniej.
# ============================================================

# id: [promień w km, odległość orbity w km (planety od Słońca, księżyce od planety)]

const REAL_BODIES := {
    "sun": [695700.0, 0.0],
    "mercury": [2439.7, 57909000.0],
    "venus": [6051.8, 108209000.0],
    "earth": [6371.0, 149597870.7],
    "moon": [1737.4, 384400.0],
    "mars": [3389.5, 227939000.0],
    "phobos": [11.3, 9376.0],
    "deimos": [6.2, 23463.0],
    "ceres": [473.0, 413700000.0],
    "jupiter": [69911.0, 778570000.0],
    "io": [1821.6, 421700.0],
    "europa": [1560.8, 671034.0],
    "ganymede": [2634.1, 1070412.0],
    "callisto": [2410.3, 1882709.0],
    "saturn": [58232.0, 1433530000.0],
    "mimas": [198.2, 185520.0],
    "enceladus": [252.1, 238020.0],
    "tethys": [531.0, 294660.0],
    "dione": [561.4, 377400.0],
    "rhea": [763.8, 527040.0],
    "titan": [2574.7, 1221870.0],
    "iapetus": [734.5, 3560820.0],
    "uranus": [25362.0, 2872460000.0],
    "miranda": [235.8, 129390.0],
    "ariel": [578.9, 191020.0],
    "umbriel": [584.7, 266300.0],
    "titania": [788.4, 435910.0],
    "oberon": [761.4, 583520.0],
    "neptune": [24622.0, 4495060000.0],
    "proteus": [210.0, 117647.0],
    "triton": [1353.4, 354759.0],
    "pluto": [1188.3, 5906380000.0],
    "makemake": [715.0, 6796000000.0],
    "charon": [606.0, 19591.0],
    "planet_x": [12000.0, 67300000000.0]
}


func _real_pos(i: int) -> Vector3:

    # Położenie ciała w świecie "prawdziwych" odległości (metry, Słońce w zerze)

    var b: Dictionary = bodies[i]
    var id := str(b["id"])

    if id == "sun":
        return Vector3.ZERO

    var data: Array = REAL_BODIES[id]
    var orbit_m := float(data[1]) * 1000.0
    var parent := str(b["parent"])

    var own: Vector3 = b["pos"]

    if parent == "":

        var sun_pos: Vector3 = bodies[int(body_index["sun"])]["pos"]

        return (own - sun_pos).normalized() * orbit_m

    var parent_i: int = body_index[parent]
    var parent_pos: Vector3 = bodies[parent_i]["pos"]

    return _real_pos(parent_i) + (own - parent_pos).normalized() * orbit_m


func _build_real_scale() -> void:

    # Dla każdego ciała: przelicznik przy powierzchni (według rozmiaru ciała)
    # oraz przelicznik daleko od niego (tak, by odległość od Ziemi była prawdziwa)

    real_tables.clear()

    var earth_i: int = body_index["earth"]
    var moon_i: int = body_index["moon"]
    var sun_i: int = body_index["sun"]

    var earth_pos: Vector3 = bodies[earth_i]["pos"]
    var sun_game: Vector3 = bodies[sun_i]["pos"]

    real_per_game_ss = AU_M / maxf(earth_pos.distance_to(sun_game), 1.0)

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]
        var data: Array = REAL_BODIES[str(b["id"])]

        var r_game: float = b["r"]
        var r_real := float(data[0]) * 1000.0

        var size_slope := r_real / r_game
        var near_d := r_game * 3.0
        var near_real := r_real * 3.0

        var ref_i := earth_i

        if i == earth_i:
            ref_i = moon_i

        var own: Vector3 = b["pos"]
        var ref_pos: Vector3 = bodies[ref_i]["pos"]

        var ref_d := own.distance_to(ref_pos)
        var ref_real := _real_pos(i).distance_to(_real_pos(ref_i))

        var far_slope := size_slope

        if ref_d > near_d * 1.05 and ref_real > near_real:
            far_slope = (ref_real - near_real) / (ref_d - near_d)

        real_tables.append({
            "r_real": r_real,
            "size_slope": size_slope,
            "far_slope": far_slope,
            "near_d": near_d,
            "near_real": near_real
        })


func _real_distance(i: int, d: float) -> float:

    # Prawdziwa odległość od środka ciała i (w metrach) dla odległości d w grze

    var tab: Dictionary = real_tables[i]
    var near_d := float(tab["near_d"])

    if d <= near_d:
        return d * float(tab["size_slope"])

    return float(tab["near_real"]) + (d - near_d) * float(tab["far_slope"])


func _real_slope(i: int, d: float) -> float:

    var tab: Dictionary = real_tables[i]

    if d <= float(tab["near_d"]):
        return float(tab["size_slope"])

    return float(tab["far_slope"])


func _real_surface_text(i: int, d_center: float) -> String:

    # Odległość od powierzchni ciała w betametrach

    var tab: Dictionary = real_tables[i]

    return _fmt_real(maxf(_real_distance(i, d_center) - float(tab["r_real"]), 0.0))


func _speed_factor() -> float:

    # Ile prawdziwych metrów przypada na metr gry w tym miejscu (do wyświetlania prędkości)

    if in_nebula:
        return ORION_REAL_PER_GAME

    var idx := target_index

    if idx < 0 or not _body_active(bodies[idx]):
        idx = nearest_index

    if idx < 0:
        return real_per_game_ss

    var center: Vector3 = bodies[idx]["pos"]

    return _real_slope(idx, _ship_center().distance_to(center))


func _real_speed_text(game_speed: float) -> String:

    return _fmt_real_speed(game_speed * _speed_factor())


func _rating_speed_text(game_speed: float) -> String:

    # Prędkość statku w sklepie: przelicznik Ziemia - Słońce

    return _fmt_real_speed(game_speed * real_per_game_ss)


func _group_digits(n: int) -> String:

    var s := str(n)
    var out := ""
    var count := 0

    for k in range(s.length() - 1, -1, -1):

        out = s[k] + out
        count += 1

        if count % 3 == 0 and k > 0:
            out = " " + out

    return out


func _fmt_real(m: float) -> String:

    var bm := m / BM
    var text := ""

    if bm < 1.0:
        text = "%d km" % int(m / 1000.0)
    elif bm < 100.0:
        text = ("%.1f" % bm).replace(".", ",") + " Bm"
    elif bm < 1.0e6:
        text = _group_digits(int(round(bm))) + " Bm"
    elif bm < 1.0e9:
        text = ("%.2f" % (bm / 1.0e6)).replace(".", ",") + " mln Bm"
    elif bm < 1.0e12:
        text = ("%.2f" % (bm / 1.0e9)).replace(".", ",") + " mld Bm"
    else:
        text = ("%.2f" % (bm / 1.0e12)).replace(".", ",") + " bln Bm"

    if m >= LY_M * 0.05:

        var ly := m / LY_M

        if ly >= 100.0:
            text += " (%d lat św.)" % int(round(ly))
        else:
            text += " (" + ("%.1f" % ly).replace(".", ",") + " lat św.)"

    return text


func _fmt_real_speed(v: float) -> String:

    if v >= LY_M * 0.01:
        return ("%.2f" % (v / LY_M)).replace(".", ",") + " lat św./s"

    var bms := v / BM

    if bms < 100.0:
        return ("%.1f" % bms).replace(".", ",") + " Bm/s"

    if bms < 1.0e6:
        return _group_digits(int(round(bms))) + " Bm/s"

    return ("%.2f" % (bms / 1.0e6)).replace(".", ",") + " mln Bm/s"


func _fmt_distance(d: float) -> String:

    if d >= 1000.0:
        return "%.1f km" % (d / 1000.0)

    return "%d m" % int(d)


func _toast(text: String, duration: float = 7.0) -> void:

    toast_label.text = text
    toast_label.visible = true
    toast_label.modulate.a = 1.0

    toast_time = duration


func _create_hud_card(canvas: CanvasLayer) -> void:

    var card := PanelContainer.new()

    var style := StyleBoxFlat.new()

    style.bg_color = Color(0.03, 0.06, 0.12, 0.8)
    style.border_color = Color(0.3, 0.8, 1.0, 0.9)
    style.set_border_width_all(2)
    style.border_width_left = 6
    style.set_corner_radius_all(14)
    style.content_margin_left = 22
    style.content_margin_right = 26
    style.content_margin_top = 12
    style.content_margin_bottom = 14
    style.shadow_color = Color(0, 0, 0, 0.5)
    style.shadow_size = 8

    card.add_theme_stylebox_override("panel", style)
    card.mouse_filter = Control.MOUSE_FILTER_IGNORE

    canvas.add_child(card)

    card.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 24)

    var row := HBoxContainer.new()

    row.add_theme_constant_override("separation", 24)
    row.mouse_filter = Control.MOUSE_FILTER_IGNORE

    card.add_child(row)

    # Statek

    var ship_box := VBoxContainer.new()

    ship_box.add_theme_constant_override("separation", 0)
    ship_box.mouse_filter = Control.MOUSE_FILTER_IGNORE

    row.add_child(ship_box)

    var ship_caption := Label.new()

    ship_caption.text = "STATEK"
    ship_caption.add_theme_font_size_override("font_size", 13)
    ship_caption.add_theme_color_override("font_color", Color(0.5, 0.72, 0.92))

    ship_box.add_child(ship_caption)

    hud_ship_label = Label.new()

    hud_ship_label.add_theme_font_size_override("font_size", 34)
    hud_ship_label.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))

    ship_box.add_child(hud_ship_label)

    var separator := VSeparator.new()

    separator.mouse_filter = Control.MOUSE_FILTER_IGNORE

    row.add_child(separator)

    # Kule

    var orb_box := VBoxContainer.new()

    orb_box.add_theme_constant_override("separation", 0)
    orb_box.mouse_filter = Control.MOUSE_FILTER_IGNORE

    row.add_child(orb_box)

    var orb_caption := Label.new()

    orb_caption.text = "KULE"
    orb_caption.add_theme_font_size_override("font_size", 13)
    orb_caption.add_theme_color_override("font_color", Color(0.5, 0.72, 0.92))

    orb_box.add_child(orb_caption)

    hud_orbs_label = Label.new()

    hud_orbs_label.add_theme_font_size_override("font_size", 34)
    hud_orbs_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))

    orb_box.add_child(hud_orbs_label)

    hud_orb_bar = ProgressBar.new()

    hud_orb_bar.min_value = 0.0
    hud_orb_bar.max_value = 100.0
    hud_orb_bar.show_percentage = false
    hud_orb_bar.custom_minimum_size = Vector2(170, 8)
    hud_orb_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

    var bar_bg := StyleBoxFlat.new()

    bar_bg.bg_color = Color(0.12, 0.17, 0.26)
    bar_bg.set_corner_radius_all(4)

    var bar_fill := StyleBoxFlat.new()

    bar_fill.bg_color = Color(1.0, 0.82, 0.25)
    bar_fill.set_corner_radius_all(4)

    hud_orb_bar.add_theme_stylebox_override("background", bar_bg)
    hud_orb_bar.add_theme_stylebox_override("fill", bar_fill)

    orb_box.add_child(hud_orb_bar)


func _update_hud_card() -> void:

    if hud_ship_label == null:
        return

    var ship_name := str(ships[equipped]["id"])

    hud_ship_label.text = ship_name

    if ship_name == "UFO":
        hud_ship_label.add_theme_color_override("font_color", Color(0.5, 1.0, 0.85))
    else:
        hud_ship_label.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))

    var collected := _count_main("collected")

    hud_orbs_label.text = "%d / %d" % [collected, main_total]
    hud_orb_bar.value = 100.0 * float(collected) / maxf(float(main_total), 1.0)


func _update_counters() -> void:

    var ship_name: String = str(ships[equipped]["id"])

    var vip_tag := ""

    if vip:
        vip_tag = "[VIP]   |   "

    counter_label.text = (
        "%sOKNO %d   |   $%d   |   STATEK: %s   |   KULE: %d/%d   |   STOJAK: %d/%d"
        % [vip_tag, current_slot, money, ship_name,
           _count_main("collected"), main_total, _count_main("placed"), main_total]
    )

    _update_hud_card()


# ============================================================
# INTERAKCJA (KAPITAN / RAKIETA / STOJAK)
# ============================================================

func _distance_to_rocket() -> float:

    var a := player.global_position
    var b := rocket.global_position

    return Vector2(a.x - b.x, a.z - b.z).length()


func _distance_to_captain() -> float:

    var a := player.global_position
    var b := captain.global_position

    return Vector2(a.x - b.x, a.z - b.z).length()


func _in_stand_zone() -> bool:

    var p := player.global_position

    return (
        absf(p.x - STAND_CENTER.x) < stand_half + 4.0
        and p.z > STAND_CENTER.z - 12.0
        and p.z < STAND_CENTER.z + 2.0
    )


func _nearest_interactable() -> String:

    var best := ""
    var best_distance := INF

    var candidates := [
        ["captain", _distance_to_captain(), TALK_DISTANCE],
        ["rocket", _distance_to_rocket(), INTERACT_DISTANCE],
        ["shop", _distance_to_shop(), SHOP_DISTANCE],
        ["mechanic", _distance_to_mechanic(), MECHANIC_DISTANCE],
        ["telescope", _distance_to_telescope(), TELESCOPE_DISTANCE]
    ]

    for c in candidates:

        var d: float = c[1]

        if d < float(c[2]) and d < best_distance:
            best_distance = d
            best = str(c[0])

    if best != "":
        return best

    if _in_stand_zone():
        return "stand"

    return ""


func _try_interaction() -> void:

    if state != State.IDLE:
        return

    var target := _nearest_interactable()

    if target == "captain":
        _begin_dialogue()

    elif target == "rocket":
        _begin_countdown()

    elif target == "shop":
        _open_shop()

    elif target == "mechanic":
        _open_workshop()

    elif target == "telescope":
        _open_telescope()

    elif target == "stand":
        _try_place()

    else:
        _toast("Podejdź do rakiety, kapitana, stoczni, mechanika Wojtka, teleskopu lub stojaka.", 3.0)


func _update_prompt() -> void:

    if state != State.IDLE:
        return

    var target := _nearest_interactable()

    if target == "captain":

        status_label.text = "NACIŚNIJ E, ABY POROZMAWIAĆ Z KAPITANEM ADAMEM"
        prompt_showing = true

    elif target == "rocket":

        status_label.text = "NACIŚNIJ E, ABY WSIĄŚĆ DO RAKIETY I STARTOWAĆ"
        prompt_showing = true

    elif target == "shop":

        status_label.text = (
            "NACIŚNIJ E: STOCZNIA ROU (PIENIĄDZE: $%d)" % money
        )
        prompt_showing = true

    elif target == "telescope":

        status_label.text = "NACIŚNIJ E: TELESKOP - OBSERWACJA GWIAZDOZBIORÓW"
        prompt_showing = true

    elif target == "mechanic":

        status_label.text = (
            "NACIŚNIJ E: MECHANIK WOJTEK - ULEPSZENIA STATKU (PIENIĄDZE: $%d)" % money
        )
        prompt_showing = true

    elif target == "stand":

        var carried := collected_count - placed_count

        if carried > 0:
            status_label.text = (
                "NACIŚNIJ E, ABY POSTAWIĆ KULĘ NA STOJAKU (%d DO POSTAWIENIA)"
                % carried
            )
        else:
            status_label.text = "STOJAK: ZBIERZ KULE W KOSMOSIE I WRÓĆ TUTAJ"

        prompt_showing = true

    elif prompt_showing:

        status_label.text = "STATUS: PORZUĆ BAZĘ I ZBIERZ WSZYSTKIE KULE"
        prompt_showing = false


# ============================================================
# KULE: ZBIERANIE, STAWIANIE NA STOJAKU, ZAPIS
# ============================================================

func _collect_body(i: int) -> void:

    var b: Dictionary = bodies[i]

    if b["collected"]:
        return

    b["collected"] = true
    collected_count += 1
    money += ORB_BONUS

    var orb: Node3D = b["orb"]
    orb.visible = false

    if b["secret"]:

        _toast(
            "ZEBRANO KULĘ Z PLANETY X!   +$%d\nWróć na Ziemię (B) i postaw ją na stojaku." % ORB_BONUS,
            10.0
        )

    else:

        _toast(
            "ZEBRANO KULĘ: %s  (%d/%d)   +$%d\n%s"
            % [b["name"], _count_main("collected"), main_total, ORB_BONUS, b["fact"]],
            8.0
        )

        if _count_main("collected") >= main_total:

            _toast(
                "WSZYSTKIE KULE ZEBRANE! Wróć na Ziemię (B) i postaw je na stojaku, a dostaniesz przepustkę VIP.",
                10.0
            )

    if target_index == i:
        _select_nearest_target()

    _save_progress()
    _update_counters()


func _try_place() -> void:

    var best := -1
    var best_distance := INF
    var player_x := player.global_position.x

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]

        if b["collected"] and not b["placed"]:

            var slot: Vector3 = b["slot_pos"]
            var d := absf(slot.x - player_x)

            if d < best_distance:
                best_distance = d
                best = i

    if best < 0:

        if collected_count == 0:
            _toast("Nie masz jeszcze żadnych kul. Poleć w kosmos i znajdź świecące kule!", 4.0)
        else:
            _toast("Wszystkie zebrane kule już stoją na stojaku.", 4.0)

        return

    _place_body(best, true)


func _place_body(i: int, animate: bool) -> void:

    var b: Dictionary = bodies[i]

    if b["placed"]:
        return

    b["placed"] = true
    placed_count += 1

    var mini_root: Node3D = b["mini_root"]
    var ghost: MeshInstance3D = b["ghost"]
    var label: Label3D = b["label"]

    ghost.visible = false
    mini_root.visible = true

    label.text = str(b["name"])
    label.modulate = Color(0.85, 0.95, 1.0)

    if not animate:
        return

    # Kula leci z rąk astronauty na swoje miejsce

    var target := mini_root.global_position

    mini_root.global_position = player.global_position + Vector3(0, 1.6, 0)
    mini_root.scale = Vector3.ONE * 0.3

    var tween := create_tween()
    tween.set_parallel(true)

    tween.tween_property(
        mini_root, "global_position", target, 1.3
    ).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

    tween.tween_property(mini_root, "scale", Vector3.ONE, 1.3)

    if b["secret"]:

        _toast("POSTAWIONO: PLANETA X! Jesteś legendą Układu Słonecznego!", 8.0)

    else:

        _toast(
            "POSTAWIONO NA STOJAKU: %s  (%d/%d)"
            % [b["name"], _count_main("placed"), main_total],
            4.0
        )

    if _count_main("placed") >= main_total:

        mission_label.text = "REALITIES OF UNIVERSE - STOJAK KOMPLETNY!"

        if not vip:
            _grant_vip(false)

    _save_progress()
    _update_counters()


func _save_progress() -> void:

    var cfg := ConfigFile.new()

    var collected := PackedStringArray()
    var placed := PackedStringArray()

    for b in bodies:

        if b["collected"]:
            collected.append(str(b["id"]))

        if b["placed"]:
            placed.append(str(b["id"]))

    var owned_ids := PackedInt32Array()

    for k in range(owned.size()):

        if owned[k]:
            owned_ids.append(k)

    cfg.set_value("progress", "collected", collected)
    cfg.set_value("progress", "placed", placed)
    cfg.set_value("progress", "talked", talked_once)
    cfg.set_value("progress", "money", money)
    cfg.set_value("progress", "owned", owned_ids)
    cfg.set_value("progress", "equipped", equipped)
    cfg.set_value("progress", "upgrades", PackedInt32Array(upgrades))
    cfg.set_value("progress", "orion_unlocked", orion_unlocked)
    cfg.set_value("progress", "orion_rewarded", orion_rewarded)
    cfg.set_value("progress", "blaster_level", blaster_level)
    cfg.set_value("progress", "observed", PackedStringArray(observed_cons.keys()))
    cfg.set_value("progress", "orion_claimed", PackedStringArray(orion_claimed.keys()))
    cfg.set_value("progress", "vip", vip)
    cfg.set_value("progress", "playtime", play_time)
    cfg.set_value("progress", "saved_at", Time.get_datetime_string_from_system(false, true))

    cfg.save(_slot_path(current_slot))


func _load_progress() -> void:

    var cfg := ConfigFile.new()

    if cfg.load(_slot_path(current_slot)) != OK:
        return

    var collected: PackedStringArray = cfg.get_value(
        "progress", "collected", PackedStringArray()
    )

    var placed: PackedStringArray = cfg.get_value(
        "progress", "placed", PackedStringArray()
    )

    var owned_ids: PackedInt32Array = cfg.get_value(
        "progress", "owned", PackedInt32Array([0])
    )

    talked_once = cfg.get_value("progress", "talked", false)
    money = cfg.get_value("progress", "money", 0)
    equipped = cfg.get_value("progress", "equipped", 0)
    play_time = float(cfg.get_value("progress", "playtime", 0.0))
    vip = bool(cfg.get_value("progress", "vip", false))

    var saved_upgrades: PackedInt32Array = cfg.get_value(
        "progress", "upgrades", PackedInt32Array()
    )

    for k in range(upgrades.size()):

        if k < saved_upgrades.size():
            upgrades[k] = clampi(saved_upgrades[k], 0, MAX_UPGRADES)
        else:
            upgrades[k] = 0

    # Gwiazdozbiór Oriona (odblokowany po pokonaniu Cyklopa)

    orion_unlocked = bool(cfg.get_value("progress", "orion_unlocked", false))
    orion_rewarded = bool(cfg.get_value("progress", "orion_rewarded", false))
    blaster_level = clampi(int(cfg.get_value("progress", "blaster_level", 0)), 0, 1)

    var saved_observed: PackedStringArray = cfg.get_value("progress", "observed", PackedStringArray())

    observed_cons.clear()

    for observed_id in saved_observed:
        observed_cons[observed_id] = true

    var saved_claimed: PackedStringArray = cfg.get_value(
        "progress", "orion_claimed", PackedStringArray()
    )

    orion_claimed.clear()

    var valid_ids := []

    for def in _orion_defs():
        valid_ids.append(str(def["id"]))

    for claimed_id in saved_claimed:

        if valid_ids.has(claimed_id):
            orion_claimed[claimed_id] = true

    _refresh_orion_hologram()

    for k in range(owned.size()):
        owned[k] = owned_ids.has(k)

    owned[0] = true

    if equipped < 0 or equipped >= ships.size() or not owned[equipped]:
        equipped = 0

    for id in collected:

        if body_index.has(id):

            var b: Dictionary = bodies[body_index[id]]

            if not b["collected"]:
                b["collected"] = true
                collected_count += 1

    for id in placed:

        if body_index.has(id):

            var i: int = body_index[id]
            var b2: Dictionary = bodies[i]

            if not b2["collected"]:
                b2["collected"] = true
                collected_count += 1

            _place_body(i, false)

    # Wypełniony stojak = przepustka VIP (także dla starszych zapisów)

    if _count_main("placed") >= main_total:

        vip = true
        mission_label.text = "REALITIES OF UNIVERSE - STOJAK KOMPLETNY!"

    _apply_vip_state()


func _return_to_menu() -> void:

    # Zapis bieżącego okna i powrót do wyboru okien

    _save_progress()

    Engine.remove_meta("rou_slot")

    get_tree().reload_current_scene()


# ============================================================
# CELE (ZNACZNIK NA EKRANIE)
# ============================================================

func _select_nearest_target() -> void:

    var best := -1
    var best_distance := INF
    var center := _ship_center()

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]

        if b["collected"] or not _body_active(b):
            continue

        var orb_pos: Vector3 = b["orb_pos"]
        var d := center.distance_to(orb_pos)

        if d < best_distance:
            best_distance = d
            best = i

    target_index = best


func _cycle_target() -> void:

    # W mgławicy TAB przełącza znacznik: Cyklop / pierścień powrotu

    if in_nebula:

        # Kolejność znaczników: Cyklop -> gwiazdozbiór Oriona -> powrót

        var order := [0, 2, 1]
        var current: int = order.find(nebula_marker_mode)

        for k in range(1, 4):

            var candidate: int = order[(current + k) % 3]

            if candidate == 0 and not boss_alive:
                continue

            if candidate == 2 and _orion_remaining() <= 0:
                continue

            nebula_marker_mode = candidate

            if candidate == 0:
                _toast("ZNACZNIK: CYKLOP MGŁAWICY", 2.0)
            elif candidate == 2:
                _toast("ZNACZNIK: GWIAZDOZBIÓR ORIONA", 2.0)
            else:
                _toast("ZNACZNIK: POWRÓT DO UKŁADU SŁONECZNEGO", 2.0)

            return

        return

    var start := maxi(target_index, 0)

    for k in range(1, bodies.size() + 1):

        var idx := (start + k) % bodies.size()
        var b: Dictionary = bodies[idx]

        if not b["collected"] and _body_active(b):

            target_index = idx
            _toast("CEL: " + str(b["name"]), 2.5)
            return


func _update_marker() -> void:

    var active := state == State.FLYING or state == State.LIFTOFF

    if active and in_nebula:

        var star_index := _orion_marker_star()

        if nebula_marker_mode == 0 and boss_alive:

            _place_marker(boss_root.global_position, "CYKLOP MGŁAWICY")

        elif nebula_marker_mode == 2 and star_index >= 0:

            var marker_star: Dictionary = orion_stars[star_index]
            var marker_node: Node3D = marker_star["node"]

            _place_marker(marker_node.global_position, "ORION: " + str(marker_star["name"]), ORION_REAL_PER_GAME)

        else:

            _place_marker(nebula_return_portal.global_position, "POWRÓT DO UKŁADU SŁONECZNEGO", ORION_REAL_PER_GAME)

        return

    if not active or target_index < 0:
        marker_label.visible = false
        return

    var b: Dictionary = bodies[target_index]

    if b["collected"]:

        _select_nearest_target()

        if target_index < 0:
            marker_label.visible = false
            return

        b = bodies[target_index]

    var pos: Vector3 = b["orb_pos"]
    var distance := _ship_center().distance_to(pos)

    var viewport_size := get_viewport().get_visible_rect().size
    var screen := ship_camera.unproject_position(pos)

    if ship_camera.is_position_behind(pos):
        screen = viewport_size - screen

    var margin := 70.0

    screen.x = clampf(screen.x, margin, viewport_size.x - margin)
    screen.y = clampf(screen.y, margin, viewport_size.y - margin)

    marker_label.text = "[ %s ]\n%s" % [b["name"], _real_surface_text(target_index, _ship_center().distance_to(b["pos"]))]
    marker_label.position = screen - marker_label.size * 0.5
    marker_label.visible = true


# ============================================================
# ROZMOWA Z KAPITANEM ADAMEM (TYLKO ZADANIE: ZBIERAJ KULE)
# ============================================================

func _build_dialogue_steps() -> void:

    dialogue_steps.clear()

    var total := main_total
    var main_collected := _count_main("collected")
    var main_placed := _count_main("placed")
    var carried := collected_count - placed_count

    if main_placed >= total:

        dialogue_steps.append(
            "Fantastycznie, astronauto! Wszystkie %d kul stoją na stojaku. Jesteś prawdziwym odkrywcą Układu Słonecznego!" % total
        )

        var x_body: Dictionary = bodies[body_index["planet_x"]]

        if x_body["placed"]:

            dialogue_steps.append("Nawet Planeta X stoi już na stojaku. Jesteś legendą z przepustką VIP!")

        else:

            dialogue_steps.append("Dostajesz przepustkę VIP! Daleko za Plutonem pojawiła się Planeta X, której nie ma na żadnej zwykłej mapie.")

            if x_body["collected"]:
                dialogue_steps.append("Masz już kulę z Planety X. Postaw ją na stojaku, żeby zamknąć kolekcję.")
            else:
                dialogue_steps.append("Poleć tam i wykop jej kulę. Znacznik na ekranie pokaże kierunek, a odłamki na tej planecie są warte fortunę.")

        dialogue_steps.append(BM_DIALOGUE)

        return

    if not talked_once:

        dialogue_steps.append("Witaj w Bazie Ekspedycyjnej, astronauto! Nazywam się kapitan Adam.")
        dialogue_steps.append("Na tym wielkim stojaku brakuje miniatur wszystkich ciał niebieskich: Słońca, planet i ich księżyców.")
        dialogue_steps.append("Kule są ukryte w ziemi na planetach i księżycach. Wsiądź do rakiety, zleć nisko nad powierzchnię, naciśnij L i wyląduj. Detektor wskaże Ci miejsce, a kulę wykopiesz kilofem.")
        dialogue_steps.append("Na powierzchni leżą też odłamki i złoża. Za nie dostaniesz pieniądze. Słońce i gazowe olbrzymy nie mają twardego gruntu, tam kule zbierzesz w locie.")
        dialogue_steps.append("Wróć na Ziemię klawiszem B, postaw kule na stojaku, a za pieniądze kup w stoczni lepszy statek, ROU-03. Powodzenia!")
        dialogue_steps.append(BM_DIALOGUE)

        dialogue_steps.append(TELESCOPE_HINT)

        if blaster_level < 1:
            dialogue_steps.append(TYMON_HINT)

        dialogue_steps.append("Gdy postawisz wszystkie kule, dostaniesz przepustkę VIP. Podobno otwiera drogę do czegoś, czego nie ma na mapach...")
        dialogue_steps.append("A wysoko nad bazą świeci pierścień teleportu do Mgławicy Oriona. Przeleć przez niego statkiem, jeśli zechcesz zobaczyć coś niezwykłego.")
        return

    dialogue_steps.append(
        "Zebrałeś %d z %d kul, a na stojaku stoi ich %d." % [main_collected, total, main_placed]
    )

    if carried > 0:
        dialogue_steps.append(
            "Masz u siebie %d kul do postawienia. Podejdź do stojaka i naciśnij E." % carried
        )
    else:
        dialogue_steps.append(
            "Wsiadaj do rakiety i leć po kolejne kule. Pamiętaj: wylądować możesz klawiszem L, a kulę wykopiesz kilofem."
        )

    if not owned[2]:

        dialogue_steps.append(
            "Masz $%d. Statek ROU-03 kosztuje w stoczni $%d." % [money, int(ships[2]["price"])]
        )

    dialogue_steps.append("Nad bazą świeci pierścień teleportu do Mgławicy Oriona. Warto tam zajrzeć po kryształy.")
    dialogue_steps.append(BM_DIALOGUE)

    dialogue_steps.append(TELESCOPE_HINT)

    if blaster_level < 1:
        dialogue_steps.append(TYMON_HINT)

    var missing := PackedStringArray()

    for b in bodies:

        if not b["collected"] and not b["secret"]:
            missing.append(str(b["name"]))

        if missing.size() >= 4:
            break

    if missing.size() > 0:
        dialogue_steps.append("Brakuje jeszcze między innymi: " + ", ".join(missing) + ".")


func _begin_dialogue() -> void:

    _build_dialogue_steps()

    dialogue_speaker = "KAPITAN ADAM"

    talked_once = true

    state = State.TALKING
    prompt_showing = false

    player.velocity = Vector3.ZERO
    player.visible = false

    saved_pivot_yaw = camera_pivot.rotation.y

    crosshair.visible = false
    dialogue_panel.visible = true

    dialogue_index = 0
    _show_dialogue_step()

    status_label.text = "ROZMOWA Z KAPITANEM ADAMEM"

    _save_progress()


func _show_dialogue_step() -> void:

    dialogue_name.text = dialogue_speaker
    dialogue_text.text = dialogue_steps[dialogue_index]
    dialogue_text.visible_characters = 0

    dialogue_typing = 0.0


func _dialogue_is_typing() -> bool:

    return dialogue_typing < float(dialogue_text.text.length())


func _dialogue_advance() -> void:

    if _dialogue_is_typing():

        dialogue_typing = float(dialogue_text.text.length())
        dialogue_text.visible_characters = -1
        return

    dialogue_index += 1

    if dialogue_index >= dialogue_steps.size():
        _end_dialogue()
    else:
        _show_dialogue_step()


func _end_dialogue() -> void:

    state = State.IDLE

    dialogue_panel.visible = false

    crosshair.visible = true
    player.visible = true

    camera.position = Vector3(0, 2.0, 7.0)
    camera.rotation.x = camera_pitch

    camera_pivot.rotation = Vector3(0.0, saved_pivot_yaw, 0.0)

    _update_camera()

    status_label.text = "STATUS: PORZUĆ BAZĘ I ZBIERZ WSZYSTKIE KULE"


func _update_dialogue(delta: float) -> void:

    if _dialogue_is_typing():

        dialogue_typing += delta * 55.0
        dialogue_text.visible_characters = int(dialogue_typing)

    else:

        dialogue_text.visible_characters = -1

    # Kamera skupiona na kapitanie

    var focus_position := captain.global_position + Vector3(0, 1.6, 0)

    var blend := 1.0 - exp(-4.0 * delta)

    camera_pivot.global_position = camera_pivot.global_position.lerp(
        focus_position,
        blend
    )

    # Kapitan patrzy w stronę -Z, więc kamera stoi przed nim i patrzy w +Z

    camera_pivot.rotation.y = lerp_angle(
        camera_pivot.rotation.y,
        PI,
        blend
    )

    camera.position = camera.position.lerp(Vector3(0, 0.6, 4.5), blend)
    camera.rotation.x = lerpf(camera.rotation.x, 0.0, blend)


# ============================================================
# ODLICZANIE I START
# ============================================================

func _begin_countdown() -> void:

    state = State.COUNTDOWN
    countdown = COUNTDOWN_TIME
    prompt_showing = false

    player.velocity = Vector3.ZERO

    status_label.text = "PRZYGOTOWANIE DO STARTU"


func _update_countdown(delta: float) -> void:

    countdown -= delta

    if countdown > 0.0:

        var number := ceili(countdown)

        status_label.text = "START ZA: " + str(number)
        center_label.text = str(number)

    else:

        center_label.text = ""
        _start_liftoff()


func _start_liftoff() -> void:

    state = State.LIFTOFF

    liftoff_time = 0.0
    ship_velocity = Vector3.ZERO
    throttle = 0.0
    mouse_accum = Vector2.ZERO

    # Rakieta startuje nosem w górę (-Z lotu = +Y świata)

    flight_basis = Basis(Vector3.RIGHT, PI / 2.0)

    player.visible = false
    crosshair.visible = false
    controls_label.visible = hud_hints

    ship_camera.global_position = rocket.global_position + Vector3(0, 8, 40)
    ship_camera.look_at(rocket.global_position + Vector3(0, 4, 0), Vector3.UP)
    ship_camera.current = true

    cam_quat = Quaternion(ship_camera.global_transform.basis.orthonormalized())

    _select_nearest_target()

    info_label.text = "AUTOPILOT: WZNOSZENIE... ZA CHWILĘ PRZEJMIESZ STEROWANIE"
    status_label.text = "ROU-01: SILNIKI URUCHOMIONE"

    _toast("Cel: świecące kule przy planetach i księżycach. Leć powoli!", 6.0)


# ============================================================
# LOT: WZNOSZENIE (AUTOPILOT) I LOT SWOBODNY (TY STERUJESZ)
# ============================================================

func _update_nearest() -> void:

    var center := _ship_center()

    # W mgławicy "powierzchnią" jest okolica Trapezu Oriona (spowalnia statek)

    if in_nebula:

        nearest_surface = maxf(center.distance_to(NEBULA_CENTER) - 400.0, 0.0)
        nearest_name = "TRAPEZ ORIONA"
        nearest_index = -1
        return

    nearest_surface = INF

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]

        if not _body_active(b):
            continue

        var body_center: Vector3 = b["pos"]
        var d := center.distance_to(body_center) - float(b["r"])

        if d < nearest_surface:
            nearest_surface = d
            nearest_name = str(b["name"])
            nearest_index = i


func _update_ship_camera(delta: float) -> void:

    var center := _ship_center()

    var chase_offset := Vector3(0, 7, 30)
    var side_offset := Vector3(0, 8, 40)

    var flight_quat := Quaternion(flight_basis.orthonormalized())

    var speed := ship_velocity.length()

    if state == State.LIFTOFF:

        # Widok z boku, który płynnie przechodzi w kamerę za rakietą

        var blend := smoothstep(4.0, LIFTOFF_DURATION, liftoff_time)

        var side_basis := Basis.looking_at(
            -side_offset.normalized(),
            Vector3.UP
        )

        cam_quat = Quaternion(side_basis).slerp(flight_quat, blend)

        var chase_pos := center + Basis(cam_quat) * chase_offset

        ship_camera.global_transform = Transform3D(
            Basis(cam_quat),
            (center + side_offset).lerp(chase_pos, blend)
        )

        var shake := clampf(1.0 - liftoff_time / 6.0, 0.0, 1.0) * 0.12

        ship_camera.h_offset = randf_range(-shake, shake)
        ship_camera.v_offset = randf_range(-shake, shake)

    else:

        cam_quat = cam_quat.slerp(flight_quat, 1.0 - exp(-5.0 * delta))

        ship_camera.h_offset = 0.0
        ship_camera.v_offset = 0.0

        ship_camera.global_transform = Transform3D(
            Basis(cam_quat),
            center + Basis(cam_quat) * chase_offset
        )

    var target_fov := 68.0 + 22.0 * clampf(speed / _stat("hyper"), 0.0, 1.0)

    ship_camera.fov = lerpf(ship_camera.fov, target_fov, 1.0 - exp(-4.0 * delta))

    ship_camera.near = clampf(nearest_surface / 1500.0, 0.3, 12.0)


func _update_liftoff(delta: float) -> void:

    liftoff_time += delta

    _update_nearest()

    var speed := minf(liftoff_time * 9.0, 55.0)

    ship_velocity = Vector3.UP * speed

    rocket.global_position += ship_velocity * delta
    rocket.basis = Basis.IDENTITY

    _set_engine(1.0)

    _update_ship_camera(delta)

    if liftoff_time >= LIFTOFF_DURATION:

        state = State.FLYING
        throttle = 0.6

        info_label.text = ""

        _toast("STEROWANIE W TWOICH RĘKACH! Leć do znacznika celu.", 6.0)


func _update_flight(delta: float) -> void:

    _update_nearest()

    # --- Kierunek: mysz + przechył ---

    var look := mouse_accum * FLIGHT_MOUSE_SENSITIVITY * mouse_scale
    mouse_accum = Vector2.ZERO
    look = look.limit_length(0.15)

    var roll_input := (
        Input.get_action_strength("roll_left")
        - Input.get_action_strength("roll_right")
    )

    flight_basis = flight_basis * Basis(Vector3.UP, -look.x)
    flight_basis = flight_basis * Basis(Vector3.RIGHT, -look.y)
    flight_basis = flight_basis * Basis(Vector3.BACK, roll_input * 1.4 * delta)
    flight_basis = flight_basis.orthonormalized()

    # --- Ciąg ---

    if Input.is_action_pressed("move_forward"):
        throttle = minf(throttle + 0.4 * delta, 1.0)

    if Input.is_action_pressed("move_backward"):
        throttle = maxf(throttle - 0.6 * delta, 0.0)

    if Input.is_action_pressed("stop_engine"):
        throttle = 0.0

    var hyper := Input.is_action_pressed("run")

    var mode_max := _stat("cruise")

    if hyper:
        mode_max = _stat("hyper")

    # Przy powierzchni ciał niebieskich lot zawsze zwalnia

    var speed_limit := minf(
        mode_max,
        maxf(MIN_NEAR_SPEED, nearest_surface * 0.35)
    )

    var forward := -flight_basis.z
    var right := flight_basis.x
    var up := flight_basis.y

    var strafe := (
        Input.get_action_strength("move_right")
        - Input.get_action_strength("move_left")
    )

    var vertical := (
        Input.get_action_strength("jump")
        - Input.get_action_strength("fly_down")
    )

    var lateral_speed := minf(speed_limit, _stat("strafe"))

    var desired := (
        forward * (throttle * speed_limit)
        + right * (strafe * lateral_speed)
        + up * (vertical * lateral_speed)
    )

    var acceleration := maxf(25.0, speed_limit * 0.9)

    # Hamowanie jest silniejsze przy dużych prędkościach (UFO!)

    var brake_rate := acceleration

    if desired.length() < ship_velocity.length():
        brake_rate = maxf(acceleration, ship_velocity.length() * 2.0)

    ship_velocity = ship_velocity.move_toward(desired, brake_rate * delta)

    # Ruch w krokach, żeby przy dużej prędkości statek nie przeskoczył ciała

    var prev_center := _ship_center()

    var steps := clampi(int(ceil(ship_velocity.length() * delta / 120.0)), 1, 400)
    var step_delta := delta / float(steps)

    for sub_step in range(steps):

        rocket.global_position += ship_velocity * step_delta
        _resolve_ship_collisions()

    var center := _ship_center()

    # Przelot przez pierścień teleportu

    _check_portals(prev_center, center)

    if state == State.WARP:
        return

    # --- Orientacja rakiety (nos modelu to +Y, kierunek lotu to -Z) ---

    rocket.basis = flight_basis * Basis(Vector3.RIGHT, -PI / 2.0)

    var engine_power := clampf(
        throttle + (0.35 if hyper else 0.0),
        0.0,
        1.4
    )

    if ship_velocity.length() < 1.0 and throttle < 0.02:
        engine_power = 0.0

    _set_engine(engine_power)

    # --- Zbieranie kul i odłamków z powierzchni ---

    var pickup := _stat("pickup")

    _check_pickups(center, pickup, pickup)

    if in_nebula:
        _check_nebula_shards(center)
        _check_orion_stars(center)

    # Blaster: LPM lub F (tylko w mgławicy)

    if in_nebula and has_blaster:

        blaster_cooldown -= delta

        var wants_fire := (
            (mouse_captured and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
            or Input.is_action_pressed("fire")
        )

        if wants_fire and blaster_cooldown <= 0.0:

            blaster_cooldown = _blaster_cooldown()
            _fire_blaster()

    crosshair.visible = in_nebula and has_blaster

    _update_ship_camera(delta)

    # --- HUD ---

    var speed := ship_velocity.length()

    var shards_here := 0

    if nearest_index >= 0:
        shards_here = _shards_alive(bodies[nearest_index])

    var can_land := nearest_index >= 0 and nearest_surface <= LAND_ALTITUDE

    land_label.visible = can_land

    var detail := "ODŁAMKI: %d" % shards_here

    if nearest_index >= 0 and bodies[nearest_index]["landable"]:
        detail = "LĄDOWANIE: L"

    if in_nebula:
        detail = "KRYSZTAŁY MGŁAWICY: %d" % _nebula_shards_alive()

        if orion_unlocked:
            detail += " | ORION: %d/%d" % [orion_claimed.size(), ORION_STAR_COUNT]

        if blaster_level >= 1:
            detail += " | BLASTER MK II"

    if can_land:

        var near_body: Dictionary = bodies[nearest_index]

        if near_body["landable"]:
            land_label.text = "NACIŚNIJ L, ABY WYLĄDOWAĆ: %s" % near_body["name"]
        elif near_body["id"] == "earth":
            land_label.text = "ZIEMIA: WRÓĆ DO BAZY KLAWISZEM B"
        else:
            land_label.text = "%s: BRAK TWARDEJ POWIERZCHNI - ZBIERAJ W LOCIE" % near_body["name"]

    status_label.text = (
        "PRĘDKOŚĆ: %d m/s (%s) | CIĄG: %d%%%s"
        % [int(speed), _real_speed_text(speed), int(throttle * 100.0), " | HIPER" if hyper else ""]
    )

    var alt_text := _fmt_distance(nearest_surface)

    if nearest_index >= 0 and not in_nebula:

        var near_i: int = nearest_index
        var near_r: float = bodies[near_i]["r"]

        alt_text = _real_surface_text(near_i, nearest_surface + near_r)

    info_label.text = (
        "NAJBLIŻEJ: %s | WYS.: %s | %s | LIMIT: %d m/s"
        % [nearest_name, alt_text, detail, int(speed_limit)]
    )


# ============================================================
# POWRÓT DO BAZY
# ============================================================

func _begin_return() -> void:

    state = State.RETURNING

    return_phase = 0
    return_timer = 0.0

    fade_tint = Color(0, 0, 0)

    marker_label.visible = false
    controls_label.visible = false
    land_label.visible = false

    _set_engine(0.0)


func _update_return(delta: float) -> void:

    return_timer += delta

    if return_phase == 0:

        fade_alpha = clampf(return_timer / 0.9, 0.0, 1.0)

        if return_timer >= 0.9:

            _teleport_to_base()

            return_phase = 1
            return_timer = 0.0

    else:

        fade_alpha = 1.0 - clampf(return_timer / 0.9, 0.0, 1.0)

        if return_timer >= 0.9:

            fade_alpha = 0.0
            state = State.IDLE


func _teleport_to_base() -> void:

    if on_surface:
        _cleanup_surface()

    if in_nebula:
        _cleanup_nebula()

    fade_tint = Color(0, 0, 0)

    rocket.global_position = Vector3.ZERO
    rocket.basis = Basis.IDENTITY

    ship_velocity = Vector3.ZERO
    throttle = 0.0

    _set_engine(0.0)

    player.global_position = Vector3(-6, 0.1, 0)
    player.velocity = Vector3.ZERO
    player.rotation = Vector3.ZERO
    player.visible = true

    camera_pivot.rotation = Vector3.ZERO
    camera.position = Vector3(0, 2.0, 7.0)
    camera.rotation = Vector3(camera_pitch, 0.0, 0.0)
    camera.current = true

    ship_camera.h_offset = 0.0
    ship_camera.v_offset = 0.0

    crosshair.visible = true
    prompt_showing = false

    _select_nearest_target()

    status_label.text = "STATUS: WRÓCIŁEŚ NA ZIEMIĘ"
    info_label.text = "H - POMOC (sterowanie, misje, cele)"

    var carried := collected_count - placed_count

    if SHARD_RESPAWN:

        _respawn_shards()

        _toast(
            "Złoża odłamków odnowione! Masz $%d. Kule do postawienia: %d."
            % [money, carried],
            6.0
        )

    elif carried > 0:

        _toast(
            "Masz %d kul do postawienia. Podejdź do stojaka i naciśnij E." % carried,
            6.0
        )

    _update_counters()
    _update_camera_now()


func _update_camera_now() -> void:

    camera_pivot.global_position = player.global_position + Vector3(0, 1.3, 0)


# ============================================================
# RUCH ASTRONAUTY
# ============================================================

func _update_player(delta: float) -> void:

    if state != State.IDLE and state != State.SURFACE:
        return

    var g_scale := 1.0

    if state == State.SURFACE:
        g_scale = surface_gravity

    var input_direction := Vector2.ZERO

    input_direction.x = (
        Input.get_action_strength("move_right")
        - Input.get_action_strength("move_left")
    )

    input_direction.y = (
        Input.get_action_strength("move_backward")
        - Input.get_action_strength("move_forward")
    )

    input_direction = input_direction.normalized()

    var forward := -camera_pivot.global_basis.z
    var right := camera_pivot.global_basis.x

    forward.y = 0.0
    right.y = 0.0

    forward = forward.normalized()
    right = right.normalized()

    var direction := (
        right * input_direction.x
        - forward * input_direction.y
    )

    var current_speed := WALK_SPEED

    if Input.is_action_pressed("run"):
        current_speed = RUN_SPEED

    player.velocity.x = move_toward(
        player.velocity.x,
        direction.x * current_speed,
        ACCELERATION * delta
    )

    player.velocity.z = move_toward(
        player.velocity.z,
        direction.z * current_speed,
        ACCELERATION * delta
    )

    if not player.is_on_floor():
        player.velocity.y -= GRAVITY * g_scale * delta

    if Input.is_action_just_pressed("jump"):

        if player.is_on_floor():
            player.velocity.y = JUMP_VELOCITY * (0.6 + 0.4 * g_scale)

    if direction.length() > 0.1:

        var target_angle := atan2(-direction.x, -direction.z)

        player.rotation.y = lerp_angle(
            player.rotation.y,
            target_angle,
            delta * 10.0
        )

    player.move_and_slide()

    _animate_walk(delta)


func _animate_walk(delta: float) -> void:

    var horizontal_speed := Vector2(
        player.velocity.x,
        player.velocity.z
    ).length()

    if player.is_on_floor() and horizontal_speed > 0.5:

        walk_time += delta * horizontal_speed * 1.3

        var amount := clampf(horizontal_speed / RUN_SPEED, 0.0, 1.0)
        var swing := sin(walk_time) * 0.75 * amount

        legs[0].rotation.x = swing
        legs[1].rotation.x = -swing

        arms[0].rotation.x = -swing

        if state != State.SURFACE:
            arms[1].rotation.x = swing

    else:

        var limbs := legs + arms

        if state == State.SURFACE:
            limbs.erase(arms[1])

        for limb in limbs:
            limb.rotation.x = lerpf(limb.rotation.x, 0.0, delta * 12.0)


# ============================================================
# ŚWIAT: KAPITAN, MINIATURY, NIEBO, HUD
# ============================================================

func _update_world(delta: float) -> void:

    shop_holo.rotate_y(0.8 * delta)

    _update_mechanic(delta)
    _animate_tymon(delta)

    # Obracające się miniatury na stojaku

    for b in bodies:

        if b["placed"]:

            var spinner: Node3D = b["mini_spinner"]
            spinner.rotate_y(float(b["spin"]) * 2.0 * delta)

    # Kapitan Adam patrzy na gracza i gestykuluje

    var to_player := player.global_position - captain.global_position
    to_player.y = 0.0

    var talking := state == State.TALKING

    var can_look := (
        state == State.IDLE
        or state == State.COUNTDOWN
        or talking
    )

    if can_look and (talking or to_player.length() < 14.0):

        var target_angle := atan2(-to_player.x, -to_player.z)

        captain.rotation.y = lerp_angle(
            captain.rotation.y,
            target_angle,
            delta * 6.0
        )

    captain_time += delta

    var speaking := talking and _dialogue_is_typing()

    var right_target := 0.0
    var left_target := 0.0

    if speaking:

        right_target = 0.9 + sin(captain_time * 4.0) * 0.35
        left_target = 0.35 + sin(captain_time * 3.1 + 1.0) * 0.2

    captain_arms[1].rotation.x = lerpf(
        captain_arms[1].rotation.x, right_target, delta * 8.0
    )

    captain_arms[0].rotation.x = lerpf(
        captain_arms[0].rotation.x, left_target, delta * 8.0
    )


func _update_environment_state() -> void:

    var cam := get_viewport().get_camera_3d()

    if cam == null:
        return

    var ref := cam.global_position

    # Na powierzchni środowisko jest ustawione raz (patrz _apply_surface_environment)

    if on_surface:
        stars.global_position = ref
        return

    if in_nebula:
        _apply_nebula_environment(ref)
        stars.global_position = ref
        return

    # Światło Słońca pada zawsze od Słońca w stronę kamery

    var to_ref := ref - sun_position

    if to_ref.length() > 1.0:

        var light_dir := to_ref.normalized()
        var up_vector := Vector3.UP

        if absf(light_dir.y) > 0.99:
            up_vector = Vector3.RIGHT

        sunlight.global_basis = Basis.looking_at(light_dir, up_vector)

    # Niebo: błękitne przy ziemi, czarne w kosmosie

    var altitude := ref.distance_to(earth_center) - EARTH_RADIUS
    var day := 1.0 - smoothstep(300.0, 2200.0, altitude)

    sky_material.sky_top_color = Color(0.003, 0.005, 0.015).lerp(Color(0.15, 0.35, 0.7), day)
    sky_material.sky_horizon_color = Color(0.01, 0.012, 0.03).lerp(Color(0.55, 0.7, 0.9), day)
    sky_material.ground_bottom_color = Color(0.003, 0.004, 0.01).lerp(Color(0.1, 0.12, 0.15), day)
    sky_material.ground_horizon_color = Color(0.01, 0.012, 0.03).lerp(Color(0.4, 0.5, 0.6), day)

    environment.ambient_light_energy = lerpf(0.12, 0.5, day)

    var star_level := 1.0 - day

    star_material.albedo_color = Color(star_level, star_level, star_level)

    stars.global_position = ref


func _update_hud(delta: float) -> void:

    if toast_time > 0.0:

        toast_time -= delta
        toast_label.modulate.a = clampf(toast_time / 1.0, 0.0, 1.0)

        if toast_time <= 0.0:
            toast_label.visible = false

    if gain_time > 0.0:

        gain_time -= delta
        gain_label.modulate.a = clampf(gain_time / 0.6, 0.0, 1.0)

        if gain_time <= 0.0:
            gain_label.visible = false

    var overlay_alpha := fade_alpha
    var overlay_tint := fade_tint

    if damage_flash > fade_alpha:
        overlay_alpha = damage_flash
        overlay_tint = Color(1.0, 0.1, 0.1)

    fade_rect.color = Color(overlay_tint.r, overlay_tint.g, overlay_tint.b, overlay_alpha)

    _update_marker()
    _update_body_labels()
    _update_boss_ui()


# ============================================================
# STATKI I STOCZNIA (KUPUJESZ LEPSZY STATEK ZA ODŁAMKI)
# ============================================================

func _define_ships() -> void:

    ships.clear()

    ships.append({
        "id": "ROU-01", "price": 0,
        "cruise": 90.0, "hyper": 700.0 + HYPER_BONUS, "strafe": 40.0, "pickup": 45.0, "flame": 1.0,
        "hull": Color(0.9, 0.92, 0.95), "accent": Color(0.75, 0.04, 0.025),
        "boosters": false,
        "desc": "Startowy statek ekspedycyjny."
    })

    ships.append({
        "id": "ROU-02", "price": 1500,
        "cruise": 130.0, "hyper": 1000.0 + HYPER_BONUS, "strafe": 55.0, "pickup": 70.0, "flame": 1.2,
        "hull": Color(0.85, 0.9, 1.0), "accent": Color(0.05, 0.3, 0.8),
        "boosters": false,
        "desc": "Mocniejszy silnik i większy zasięg zbierania."
    })

    ships.append({
        "id": "ROU-03", "price": 3500,
        "cruise": 180.0, "hyper": 1600.0 + HYPER_BONUS, "strafe": 75.0, "pickup": 110.0, "flame": 1.5,
        "hull": Color(0.12, 0.13, 0.16), "accent": Color(0.95, 0.7, 0.1),
        "boosters": true,
        "desc": "Dopalacze, hiper-napęd i magnetyczny zbieracz."
    })

    # Statek VIP: dostępny tylko z przepustką VIP (cena do zmiany tutaj)

    ships.append({
        "id": "UFO", "price": 10000,
        "cruise": 3000.0, "hyper": 15000.0, "strafe": 300.0, "pickup": 250.0, "flame": 1.0,
        "hull": Color(0.72, 0.76, 0.82), "accent": Color(0.3, 1.0, 0.8),
        "boosters": false, "ufo": true, "vip_only": true,
        "desc": "VIP: latający spodek. Lot 3000 m/s, hiper 15000 m/s."
    })


func _ship_value(index: int, key: String) -> float:

    var s: Dictionary = ships[index]
    var value := float(s[key])

    # Każde ulepszenie od Wojtka: +50 do prędkości lotu i hiper-napędu

    if key == "cruise" or key == "hyper":
        value += UPGRADE_SPEED * float(upgrades[index])

    return value


func _stat(key: String) -> float:

    return _ship_value(equipped, key)


func _apply_ship_model() -> void:

    var s: Dictionary = ships[equipped]

    ship_is_ufo = bool(s.get("ufo", false))

    rocket_hull_group.visible = not ship_is_ufo
    ufo_model.visible = ship_is_ufo
    rocket_name_label.visible = not ship_is_ufo

    if ship_is_ufo:
        rocket_light.light_color = Color(0.4, 1.0, 0.8)
    else:
        rocket_light.light_color = Color(1.0, 0.5, 0.15)

    ship_hull_mat.albedo_color = s["hull"]
    ship_accent_mat.albedo_color = s["accent"]

    ship_boosters.visible = s["boosters"]

    rocket_name_label.text = str(s["id"])

    if equipped >= 2:
        rocket_name_label.modulate = Color(1.0, 0.8, 0.2)
    else:
        rocket_name_label.modulate = Color(0.05, 0.15, 0.35)

    flame_scale = float(s["flame"])


func _create_shop() -> void:

    var root := Node3D.new()
    root.name = "Stocznia"
    root.position = SHOP_POSITION

    add_child(root)

    var cyan_mat := _material(Color(0.2, 0.8, 1.0), true)

    _box(root, Vector3(6.0, 0.12, 4.0), dark_mat, Vector3(0, 0.06, 0))
    _box(root, Vector3(6.0, 0.05, 0.12), cyan_mat, Vector3(0, 0.14, -2.0))

    # Konsola (z kolizją) i pochylony ekran zwrócony w stronę -Z

    _solid_box(
        Vector3(2.4, 1.1, 0.9),
        blue_mat,
        SHOP_POSITION + Vector3(0, 0.65, 0)
    )

    _box(
        root,
        Vector3(2.2, 0.06, 0.8),
        cyan_mat,
        Vector3(0, 1.28, -0.05),
        Vector3(-30, 0, 0)
    )

    # Obracający się hologram rakiety

    shop_holo = Node3D.new()
    shop_holo.position = Vector3(0, 2.7, 0)

    root.add_child(shop_holo)

    var holo_mat := StandardMaterial3D.new()

    holo_mat.albedo_color = Color(0.3, 0.9, 1.0, 0.55)
    holo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    holo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

    _cylinder(shop_holo, 0.18, 1.2, holo_mat, Vector3.ZERO)

    var cone_mesh := CylinderMesh.new()

    cone_mesh.top_radius = 0.0
    cone_mesh.bottom_radius = 0.18
    cone_mesh.height = 0.5

    _add_mesh(shop_holo, cone_mesh, holo_mat, Vector3(0, 0.85, 0))

    var shop_sign := Label3D.new()

    shop_sign.text = "STOCZNIA ROU"
    shop_sign.font_size = 64
    shop_sign.pixel_size = 0.008
    shop_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    shop_sign.modulate = Color(0.3, 0.9, 1.0)
    shop_sign.outline_size = 10
    shop_sign.position = Vector3(0, 4.2, 0)

    root.add_child(shop_sign)


func _create_shop_ui() -> void:

    var canvas := CanvasLayer.new()
    canvas.name = "ShopInterface"
    canvas.layer = 6

    add_child(canvas)

    shop_panel = PanelContainer.new()

    var style := StyleBoxFlat.new()

    style.bg_color = Color(0.02, 0.05, 0.12, 0.92)
    style.border_color = Color(0.3, 0.9, 1.0)
    style.set_border_width_all(2)
    style.set_corner_radius_all(10)
    style.set_content_margin_all(24)

    shop_panel.add_theme_stylebox_override("panel", style)
    shop_panel.custom_minimum_size = Vector2(780, 0)
    shop_panel.visible = false

    canvas.add_child(shop_panel)

    shop_panel.set_anchors_and_offsets_preset(
        Control.PRESET_CENTER,
        Control.PRESET_MODE_MINSIZE
    )

    shop_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
    shop_panel.grow_vertical = Control.GROW_DIRECTION_BOTH

    shop_text = Label.new()
    shop_text.add_theme_font_size_override("font_size", 20)
    shop_text.add_theme_color_override("font_color", Color(0.9, 0.97, 1.0))

    shop_panel.add_child(shop_text)


func _distance_to_shop() -> float:

    var a := player.global_position

    return Vector2(a.x - SHOP_POSITION.x, a.z - SHOP_POSITION.z).length()


func _refresh_shop() -> void:

    var text := "STOCZNIA ROU          PIENIĄDZE: $%d\n\n" % money

    for i in range(ships.size()):

        var s: Dictionary = ships[i]
        var status := ""

        if i == equipped:
            status = "UŻYWASZ"
        elif owned[i]:
            status = "POSIADANY - naciśnij %d, aby wybrać" % (i + 1)
        elif bool(s.get("vip_only", false)) and not vip:
            status = "WYMAGA PRZEPUSTKI VIP (cena: $%d)" % int(s["price"])
        else:
            status = "CENA: $%d - naciśnij %d, aby kupić" % [int(s["price"]), i + 1]

        text += "[%d] %s    %s\n" % [i + 1, s["id"], status]
        text += "      %s\n" % s["desc"]
        text += "      Prędkość %d m/s (%s) | Hiper %d m/s (%s) | Zasięg zbierania %d m\n\n" % [
            int(_ship_value(i, "cruise")), _rating_speed_text(_ship_value(i, "cruise")),
            int(_ship_value(i, "hyper")), _rating_speed_text(_ship_value(i, "hyper")),
            int(s["pickup"])
        ]

    if vip:
        text += "PRZEPUSTKA VIP: AKTYWNA  (dostęp do PLANETY X i statku UFO)\n\n"
    else:
        text += "PRZEPUSTKA VIP: NIEAKTYWNA  (postaw wszystkie %d kul na stojaku)\n\n" % main_total

    text += "Q / E - wyjdź ze stoczni"

    shop_text.text = text


func _open_shop() -> void:

    state = State.SHOP
    prompt_showing = false

    player.velocity = Vector3.ZERO

    crosshair.visible = false
    shop_panel.visible = true

    _refresh_shop()

    status_label.text = "STOCZNIA ROU"


func _close_shop() -> void:

    state = State.IDLE

    shop_panel.visible = false
    crosshair.visible = true

    status_label.text = "STATUS: PORZUĆ BAZĘ I ZBIERZ WSZYSTKIE KULE"


func _shop_choose(index: int) -> void:

    if index < 0 or index >= ships.size():
        return

    var s: Dictionary = ships[index]

    if bool(s.get("vip_only", false)) and not vip:

        _toast(
            "Ten statek jest tylko dla posiadaczy przepustki VIP (postaw wszystkie kule na stojaku).",
            4.0
        )
        return

    if owned[index]:

        equipped = index
        _apply_ship_model()
        _toast("Wybrano statek " + str(s["id"]) + ".", 3.0)

    elif money >= int(s["price"]):

        money -= int(s["price"])
        owned[index] = true
        equipped = index

        _apply_ship_model()

        _toast(
            "KUPIONO STATEK %s! Wsiadaj i lecimy po więcej kul." % s["id"],
            6.0
        )

    else:

        var missing := int(s["price"]) - money

        _toast("Za mało pieniędzy. Brakuje jeszcze $%d." % missing, 3.0)

    _save_progress()
    _update_counters()
    _refresh_shop()


# ============================================================
# WARSZTAT WOJTKA: BUDYNEK, MECHANIK I ULEPSZENIA
# ============================================================

func _create_workshop() -> void:

    var c := WORKSHOP_POSITION
    var half := WORKSHOP_SIZE * 0.5
    var h := WORKSHOP_SIZE.y
    var t := 0.4

    var wall_mat := _material(Color(0.64, 0.62, 0.57))
    wall_mat.roughness = 0.9

    var roof_mat := _material(Color(0.25, 0.27, 0.30))
    var ceiling_mat := _material(Color(0.78, 0.78, 0.76))
    var floor_mat := _material(Color(0.20, 0.21, 0.23))
    floor_mat.roughness = 0.85

    var lamp_mat := _material(Color(1.0, 0.92, 0.65), true)
    var red_mat := _material(Color(0.75, 0.12, 0.1))

    # Ściany: północ, południe, wschód i zachód z drzwiami (wejście od strony platformy)

    _solid_box(Vector3(WORKSHOP_SIZE.x, h, t), wall_mat, Vector3(c.x, h * 0.5, c.z - half.z + t * 0.5))
    _solid_box(Vector3(WORKSHOP_SIZE.x, h, t), wall_mat, Vector3(c.x, h * 0.5, c.z + half.z - t * 0.5))
    _solid_box(Vector3(t, h, WORKSHOP_SIZE.z - 2.0 * t), wall_mat, Vector3(c.x + half.x - t * 0.5, h * 0.5, c.z))

    var door_w := 3.2
    var door_h := 3.0
    var seg := (WORKSHOP_SIZE.z - 2.0 * t - door_w) * 0.5
    var wall_x := c.x - half.x + t * 0.5

    _solid_box(Vector3(t, h, seg), wall_mat, Vector3(wall_x, h * 0.5, c.z - door_w * 0.5 - seg * 0.5))
    _solid_box(Vector3(t, h, seg), wall_mat, Vector3(wall_x, h * 0.5, c.z + door_w * 0.5 + seg * 0.5))

    _box(self, Vector3(t, h - door_h, door_w), wall_mat, Vector3(wall_x, door_h + (h - door_h) * 0.5, c.z))

    # Futryna drzwi

    _box(self, Vector3(0.5, door_h, 0.22), yellow_mat, Vector3(wall_x - 0.05, door_h * 0.5, c.z - door_w * 0.5))
    _box(self, Vector3(0.5, door_h, 0.22), yellow_mat, Vector3(wall_x - 0.05, door_h * 0.5, c.z + door_w * 0.5))
    _box(self, Vector3(0.5, 0.2, door_w + 0.22), yellow_mat, Vector3(wall_x - 0.05, door_h + 0.1, c.z))

    # Dach i sufit

    _box(self, Vector3(WORKSHOP_SIZE.x + 0.8, 0.35, WORKSHOP_SIZE.z + 0.8), roof_mat, Vector3(c.x, h + 0.175, c.z))
    _box(self, Vector3(WORKSHOP_SIZE.x - 2.0 * t, 0.05, WORKSHOP_SIZE.z - 2.0 * t), ceiling_mat, Vector3(c.x, h - 0.03, c.z))

    # Podłoga warsztatu z pasami ostrzegawczymi

    _box(self, Vector3(WORKSHOP_SIZE.x - 2.0 * t, 0.02, WORKSHOP_SIZE.z - 2.0 * t), floor_mat, Vector3(c.x, 0.02, c.z))

    for i in range(5):

        _box(self, Vector3(0.5, 0.01, 0.25), yellow_mat, Vector3(c.x - half.x + 1.2 + float(i) * 0.9, 0.035, c.z - door_w * 0.5 - 0.3))
        _box(self, Vector3(0.5, 0.01, 0.25), yellow_mat, Vector3(c.x - half.x + 1.2 + float(i) * 0.9, 0.035, c.z + door_w * 0.5 + 0.3))

    # Okna

    for sx in [-3.0, 3.0]:

        var wx: float = sx

        _box(self, Vector3(2.2, 1.1, 0.08), glass_mat, Vector3(c.x + wx, 2.5, c.z - half.z - 0.03))
        _box(self, Vector3(2.2, 1.1, 0.08), glass_mat, Vector3(c.x + wx, 2.5, c.z + half.z + 0.03))

    # Warsztatowy stół (z kolizją) z narzędziami

    _solid_box(Vector3(4.2, 1.0, 1.1), metal_mat, Vector3(c.x + 1.5, 0.5, c.z - half.z + t + 0.6))
    _box(self, Vector3(4.3, 0.08, 1.2), _material(Color(0.45, 0.33, 0.2)), Vector3(c.x + 1.5, 1.04, c.z - half.z + t + 0.6))

    _box(self, Vector3(0.6, 0.14, 0.22), red_mat, Vector3(c.x + 0.4, 1.15, c.z - half.z + t + 0.5))
    _box(self, Vector3(0.45, 0.12, 0.2), orange_mat, Vector3(c.x + 1.4, 1.14, c.z - half.z + t + 0.75))
    _cylinder(self, 0.12, 0.3, metal_mat, Vector3(c.x + 2.6, 1.23, c.z - half.z + t + 0.55))
    _box(self, Vector3(0.5, 0.2, 0.35), dark_mat, Vector3(c.x + 3.2, 1.18, c.z - half.z + t + 0.6))

    # Regał z częściami

    _solid_box(Vector3(2.4, 2.2, 0.6), metal_mat, Vector3(c.x - 4.2, 1.1, c.z - half.z + t + 0.35))

    for i in range(3):

        for j in range(3):

            var part_mat := orange_mat

            if (i + j) % 2 == 1:
                part_mat = blue_mat

            _box(
                self, Vector3(0.55, 0.3, 0.4), part_mat,
                Vector3(c.x - 4.9 + float(j) * 0.7, 0.35 + float(i) * 0.7, c.z - half.z + t + 0.4)
            )

    # Silnik rakiety na podstawie (w trakcie remontu)

    var engine_pos := Vector3(c.x - 2.0, 0.0, c.z + 2.8)

    _solid_cylinder(0.8, 0.6, metal_mat, engine_pos + Vector3(0, 0.3, 0))

    var bell_mesh := CylinderMesh.new()

    bell_mesh.top_radius = 0.25
    bell_mesh.bottom_radius = 0.7
    bell_mesh.height = 1.4
    bell_mesh.radial_segments = 24

    _add_mesh(self, bell_mesh, metal_mat, engine_pos + Vector3(0, 1.3, 0))
    _cylinder(self, 0.45, 1.0, orange_mat, engine_pos + Vector3(0, 2.5, 0))

    # Kowadło przed Wojtkiem i skrzynie w rogu

    _solid_box(Vector3(0.9, 0.8, 0.6), dark_mat, MECHANIC_POSITION + Vector3(-1.1, 0.4, 0))
    _box(self, Vector3(1.2, 0.12, 0.4), metal_mat, MECHANIC_POSITION + Vector3(-1.1, 0.86, 0))

    _solid_box(Vector3(1.1, 1.1, 1.1), _material(Color(0.5, 0.36, 0.2)), Vector3(c.x + 5.5, 0.55, c.z + 3.7))
    _solid_box(Vector3(0.9, 0.9, 0.9), _material(Color(0.45, 0.32, 0.18)), Vector3(c.x + 5.5, 0.45, c.z + 2.5))

    # Tablica z narzędziami na wschodniej ścianie

    _box(self, Vector3(0.08, 1.6, 3.4), dark_mat, Vector3(c.x + half.x - t - 0.05, 2.0, c.z))

    for k in range(5):

        _box(
            self, Vector3(0.1, 0.12, 0.5 + 0.1 * float(k % 3)), orange_mat,
            Vector3(c.x + half.x - t - 0.12, 1.5 + float(k % 2) * 0.5, c.z - 1.3 + float(k) * 0.65)
        )

    # Lampy i światło wnętrza

    for lx in [-3.5, 3.5]:

        var lamp_x: float = lx

        _cylinder(self, 0.02, 0.6, dark_mat, Vector3(c.x + lamp_x, h - 0.3, c.z))
        _sphere(self, 0.24, lamp_mat, Vector3(c.x + lamp_x, h - 0.7, c.z))

    var light := OmniLight3D.new()

    light.position = Vector3(c.x, h - 0.8, c.z)
    light.light_color = Color(1.0, 0.92, 0.78)
    light.light_energy = 2.4
    light.omni_range = 16.0

    add_child(light)

    var door_light := OmniLight3D.new()

    door_light.position = Vector3(c.x - half.x - 1.5, 3.2, c.z)
    door_light.light_color = Color(1.0, 0.8, 0.4)
    door_light.light_energy = 1.2
    door_light.omni_range = 8.0

    add_child(door_light)

    # Szyld nad wejściem

    var workshop_sign := Label3D.new()

    workshop_sign.text = "WARSZTAT WOJTKA"
    workshop_sign.font_size = 64
    workshop_sign.pixel_size = 0.009
    workshop_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    workshop_sign.modulate = Color(1.0, 0.7, 0.2)
    workshop_sign.outline_size = 10
    workshop_sign.position = Vector3(c.x - half.x - 0.5, h + 1.2, c.z)

    add_child(workshop_sign)

    var workshop_sign_small := Label3D.new()

    workshop_sign_small.text = "ULEPSZENIA RAKIET I UFO"
    workshop_sign_small.font_size = 48
    workshop_sign_small.pixel_size = 0.006
    workshop_sign_small.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    workshop_sign_small.modulate = Color(0.8, 0.9, 1.0)
    workshop_sign_small.outline_size = 8
    workshop_sign_small.position = Vector3(c.x - half.x - 0.5, h + 0.55, c.z)

    add_child(workshop_sign_small)


func _create_mechanic() -> void:

    mechanic = Node3D.new()
    mechanic.name = "MechanikWojtek"
    mechanic.position = MECHANIC_POSITION
    mechanic.rotation_degrees.y = 90.0

    add_child(mechanic)

    var overall_mat := _material(Color(0.1, 0.25, 0.6))
    var shirt_mat := _material(Color(0.75, 0.2, 0.12))
    var skin_mat := _material(Color(0.86, 0.66, 0.52))
    var hair_mat := _material(Color(0.25, 0.15, 0.08))
    var helmet_mat := _material(Color(0.95, 0.8, 0.1))

    var body := StaticBody3D.new()
    mechanic.add_child(body)

    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()

    capsule.radius = 0.4
    capsule.height = 1.8

    collision.shape = capsule
    collision.position.y = 0.9

    body.add_child(collision)

    var torso_mesh := CapsuleMesh.new()

    torso_mesh.radius = 0.42
    torso_mesh.height = 1.2

    _add_mesh(mechanic, torso_mesh, overall_mat, Vector3(0, 1.15, 0))

    _box(mechanic, Vector3(0.4, 0.3, 0.06), shirt_mat, Vector3(0, 1.5, -0.4))
    _box(mechanic, Vector3(0.84, 0.12, 0.52), dark_mat, Vector3(0, 0.8, 0))

    _sphere(mechanic, 0.3, skin_mat, Vector3(0, 1.95, 0))
    _sphere(mechanic, 0.04, dark_mat, Vector3(-0.11, 2.0, -0.27))
    _sphere(mechanic, 0.04, dark_mat, Vector3(0.11, 2.0, -0.27))
    _sphere(mechanic, 0.06, skin_mat, Vector3(0, 1.93, -0.3))
    _box(mechanic, Vector3(0.34, 0.07, 0.08), hair_mat, Vector3(0, 1.84, -0.28))

    _cylinder(mechanic, 0.33, 0.14, helmet_mat, Vector3(0, 2.2, 0))
    _box(mechanic, Vector3(0.56, 0.03, 0.3), helmet_mat, Vector3(0, 2.13, -0.3))
    _sphere(mechanic, 0.06, _material(Color(1.0, 1.0, 0.8), true), Vector3(0, 2.22, -0.33))

    for i in range(2):

        var side := -1.0 if i == 0 else 1.0

        var arm := Node3D.new()
        arm.position = Vector3(side * 0.54, 1.65, 0)

        mechanic.add_child(arm)

        _box(arm, Vector3(0.22, 0.85, 0.22), shirt_mat, Vector3(0, -0.4, 0))
        _sphere(arm, 0.13, skin_mat, Vector3(0, -0.87, 0))

        if i == 1:

            # Klucz w prawej ręce

            _box(arm, Vector3(0.07, 0.07, 0.55), metal_mat, Vector3(0, -0.9, -0.3))
            _cylinder(arm, 0.1, 0.06, metal_mat, Vector3(0, -0.9, -0.62))

            mechanic_arm = arm

    for i in range(2):

        var side2 := -1.0 if i == 0 else 1.0

        var leg := Node3D.new()
        leg.position = Vector3(side2 * 0.2, 0.75, 0)

        mechanic.add_child(leg)

        _box(leg, Vector3(0.27, 0.65, 0.3), overall_mat, Vector3(0, -0.33, 0))
        _box(leg, Vector3(0.3, 0.18, 0.42), dark_mat, Vector3(0, -0.66, -0.05))

    var name_label := Label3D.new()

    name_label.text = "MECHANIK WOJTEK"
    name_label.font_size = 56
    name_label.pixel_size = 0.006
    name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    name_label.modulate = Color(1.0, 0.75, 0.25)
    name_label.outline_size = 10
    name_label.position = Vector3(0, 2.75, 0)

    mechanic.add_child(name_label)


func _update_mechanic(delta: float) -> void:

    if mechanic == null or player == null:
        return

    mechanic_time += delta

    var to_player := player.global_position - mechanic.global_position
    to_player.y = 0.0

    var talking := state == State.WORKSHOP

    var near := to_player.length() < 9.0 and (state == State.IDLE or talking)

    var arm_target := 0.0

    if near:

        # Wojtek odwraca się do klienta i macha kluczem

        var target_angle := atan2(-to_player.x, -to_player.z)

        mechanic.rotation.y = lerp_angle(mechanic.rotation.y, target_angle, delta * 5.0)

        if talking:
            arm_target = 0.9 + sin(mechanic_time * 4.0) * 0.35

    else:

        # Bez klienta Wojtek stuka kluczem w kowadło

        mechanic.rotation.y = lerp_angle(mechanic.rotation.y, PI * 0.5, delta * 4.0)

        arm_target = 0.9 + sin(mechanic_time * 7.0) * 0.5

    mechanic_arm.rotation.x = lerpf(mechanic_arm.rotation.x, arm_target, minf(delta * 10.0, 1.0))


func _distance_to_mechanic() -> float:

    var a := player.global_position
    var b := mechanic.global_position

    return Vector2(a.x - b.x, a.z - b.z).length()


func _create_workshop_ui() -> void:

    var canvas := CanvasLayer.new()
    canvas.name = "WorkshopInterface"
    canvas.layer = 6

    add_child(canvas)

    workshop_panel = PanelContainer.new()

    var style := StyleBoxFlat.new()

    style.bg_color = Color(0.1, 0.06, 0.02, 0.93)
    style.border_color = Color(1.0, 0.7, 0.2)
    style.set_border_width_all(2)
    style.set_corner_radius_all(10)
    style.set_content_margin_all(24)

    workshop_panel.add_theme_stylebox_override("panel", style)
    workshop_panel.custom_minimum_size = Vector2(820, 0)
    workshop_panel.visible = false

    canvas.add_child(workshop_panel)

    workshop_panel.set_anchors_and_offsets_preset(
        Control.PRESET_CENTER,
        Control.PRESET_MODE_MINSIZE
    )

    workshop_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
    workshop_panel.grow_vertical = Control.GROW_DIRECTION_BOTH

    workshop_text = Label.new()
    workshop_text.add_theme_font_size_override("font_size", 20)
    workshop_text.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85))

    workshop_panel.add_child(workshop_text)


func _upgrade_cost(done: int) -> int:

    return UPGRADE_BASE_COST + UPGRADE_COST_STEP * done


func _refresh_workshop() -> void:

    var text := "WARSZTAT WOJTKA          PIENIĄDZE: $%d\n\n" % money

    text += "Wojtek: „%s”\n\n" % workshop_line

    text += "Każde ulepszenie: +%d m/s (+%s) do prędkości lotu i hiper-napędu (maks. %d ulepszeń na statek).\n" % [
        int(UPGRADE_SPEED), _rating_speed_text(UPGRADE_SPEED), MAX_UPGRADES
    ]
    text += "Pierwsze kosztuje $%d, każde kolejne o $%d więcej.\n\n" % [
        UPGRADE_BASE_COST, UPGRADE_COST_STEP
    ]

    for i in range(ships.size()):

        var s: Dictionary = ships[i]
        var done: int = upgrades[i]

        var title := "[%d] %s" % [i + 1, s["id"]]

        if i == equipped:
            title += "    (UŻYWASZ)"

        text += title + "\n"

        if not owned[i]:

            if bool(s.get("vip_only", false)) and not vip:
                text += "      Statek tylko dla posiadaczy przepustki VIP\n\n"
            else:
                text += "      Nie posiadasz tego statku (kup go w stoczni)\n\n"

            continue

        text += "      Ulepszenia: %d/%d  |  Prędkość %d m/s (%s)  |  Hiper %d m/s (%s)\n" % [
            done, MAX_UPGRADES,
            int(_ship_value(i, "cruise")), _rating_speed_text(_ship_value(i, "cruise")),
            int(_ship_value(i, "hyper")), _rating_speed_text(_ship_value(i, "hyper"))
        ]

        if done >= MAX_UPGRADES:

            text += "      MAKSYMALNY POZIOM - Wojtek nie ma już nic do dokręcenia\n\n"

        else:

            var cost := _upgrade_cost(done)

            if money >= cost:
                text += "      Następne ulepszenie: $%d  -  naciśnij %d\n\n" % [cost, i + 1]
            else:
                text += "      Następne ulepszenie: $%d  (brakuje $%d)\n\n" % [cost, cost - money]

    text += "Q / E - wyjdź z warsztatu"

    workshop_text.text = text


func _open_workshop() -> void:

    var lines := [
        "Dobry silnik to szczęśliwy kosmonauta!",
        "Dokręcę ci parę śrubek, a rakieta poleci szybciej.",
        "Nie za darmo, ale warto. Szybszy statek to więcej kul.",
        "Dla twojego statku zrobię wszystko. Za odpowiednią cenę.",
        "Pamiętaj: prędkość to nie wszystko. Ale bardzo pomaga."
    ]

    workshop_line = str(lines[randi() % lines.size()])

    state = State.WORKSHOP
    prompt_showing = false

    player.velocity = Vector3.ZERO

    crosshair.visible = false
    workshop_panel.visible = true

    _refresh_workshop()

    status_label.text = "WARSZTAT WOJTKA"


func _close_workshop() -> void:

    state = State.IDLE

    workshop_panel.visible = false
    crosshair.visible = true

    status_label.text = "STATUS: PORZUĆ BAZĘ I ZBIERZ WSZYSTKIE KULE"


func _workshop_choose(index: int) -> void:

    if index < 0 or index >= ships.size():
        return

    var s: Dictionary = ships[index]

    if not owned[index]:

        _toast("Nie masz tego statku. Najpierw kup go w stoczni.", 3.0)
        return

    var done: int = upgrades[index]

    if done >= MAX_UPGRADES:

        _toast("Statek %s ma już maksymalny poziom ulepszeń." % s["id"], 3.0)
        return

    var cost := _upgrade_cost(done)

    if money < cost:

        _toast("Za mało pieniędzy. Brakuje jeszcze $%d." % (cost - money), 3.0)
        return

    money -= cost
    upgrades[index] = done + 1

    _toast(
        "ULEPSZONO %s!  Ulepszenia: %d/%d, prędkość %d m/s, hiper %d m/s" % [
            s["id"], done + 1, MAX_UPGRADES,
            int(_ship_value(index, "cruise")), int(_ship_value(index, "hyper"))
        ],
        4.0
    )

    _save_progress()
    _update_counters()
    _refresh_workshop()


# ============================================================
# GWIAZDOZBIÓR ORIONA (po pokonaniu Cyklopa)
# Każdą z 10 gwiazd strzeże wróg. Pokonaj go i wleć w gwiazdę.
# ============================================================

func _orion_defs() -> Array:

    # 7 najjaśniejszych gwiazd Oriona. ra/dec: położenie na niebie (stopnie),
    # ly: prawdziwa odległość od Ziemi w latach świetlnych, type: sposób ataku strażnika

    return [
        {"id": "betelgeza", "name": "BETELGEZA", "ra": 88.79, "dec": 7.41, "ly": 550.0, "color": Color(1.0, 0.45, 0.25), "radius": 260.0, "type": "homing", "hp": 600.0, "elite": true},
        {"id": "bellatriks", "name": "BELLATRIKS", "ra": 81.28, "dec": 6.35, "ly": 250.0, "color": Color(0.65, 0.8, 1.0), "radius": 190.0, "type": "fan", "hp": 360.0, "elite": false},
        {"id": "alnitak", "name": "ALNITAK", "ra": 85.19, "dec": -1.94, "ly": 1260.0, "color": Color(0.65, 0.8, 1.0), "radius": 180.0, "type": "aimed", "hp": 200.0, "elite": false},
        {"id": "alnilam", "name": "ALNILAM", "ra": 84.05, "dec": -1.20, "ly": 2000.0, "color": Color(0.7, 0.85, 1.0), "radius": 200.0, "type": "fan", "hp": 240.0, "elite": false},
        {"id": "mintaka", "name": "MINTAKA", "ra": 83.00, "dec": -0.30, "ly": 1200.0, "color": Color(0.65, 0.8, 1.0), "radius": 180.0, "type": "aimed", "hp": 240.0, "elite": false},
        {"id": "saiph", "name": "SAIPH", "ra": 86.94, "dec": -9.67, "ly": 650.0, "color": Color(0.65, 0.78, 1.0), "radius": 190.0, "type": "burst", "hp": 360.0, "elite": false},
        {"id": "rigel", "name": "RIGEL", "ra": 78.63, "dec": -8.20, "ly": 860.0, "color": Color(0.6, 0.75, 1.0), "radius": 240.0, "type": "mix", "hp": 720.0, "elite": true}
    ]


func _orion_line_pairs() -> Array:

    return [
        ["betelgeza", "bellatriks"],
        ["betelgeza", "alnitak"], ["bellatriks", "mintaka"],
        ["alnitak", "alnilam"], ["alnilam", "mintaka"],
        ["alnitak", "saiph"], ["mintaka", "rigel"]
    ]


func _orion_star_pos(def: Dictionary) -> Vector3:

    # Prawdziwy układ 3D: kierunek z nieba (RA/Dec) i odległość w latach świetlnych.
    # Początkiem jest portal (Ziemia), więc stąd Orion wygląda jak z Ziemi.

    var ra := deg_to_rad(float(def["ra"]))
    var dec := deg_to_rad(float(def["dec"]))
    var ly := float(def["ly"])

    var p := Vector3(cos(dec) * cos(ra), cos(dec) * sin(ra), sin(dec)) * ly

    var ra0 := deg_to_rad(83.82)
    var dec0 := deg_to_rad(-5.39)

    var forward := Vector3(cos(dec0) * cos(ra0), cos(dec0) * sin(ra0), sin(dec0))
    var east := Vector3(-sin(ra0), cos(ra0), 0.0)
    var north := Vector3(-sin(dec0) * cos(ra0), -sin(dec0) * sin(ra0), cos(dec0))

    var depth := p.dot(forward)
    var up := p.dot(north)
    var right := -p.dot(east)

    return ORION_ORIGIN + Vector3(depth, up, right) * ORION_SCALE_LY


func _orion_sky_xy(def: Dictionary) -> Vector2:

    # Mapa nieba dla hologramu (jak widać z Ziemi: wschód po lewej)

    return Vector2(-(float(def["ra"]) - 83.8) / 2.4, float(def["dec"]) / 2.4)


func _orion_remaining() -> int:

    if not orion_unlocked:
        return 0

    return ORION_STAR_COUNT - orion_claimed.size()


func _orion_marker_star() -> int:

    # Najbliższa jeszcze niezdobyta gwiazda

    if not orion_unlocked or orion_stars.is_empty():
        return -1

    var ship := _ship_center()
    var best := -1
    var best_distance := INF

    for i in range(orion_stars.size()):

        var s: Dictionary = orion_stars[i]

        if bool(s["claimed"]):
            continue

        var node: Node3D = s["node"]
        var d := node.global_position.distance_to(ship)

        if d < best_distance:
            best_distance = d
            best = i

    return best


func _make_line(parent: Node3D, a: Vector3, b: Vector3, radius: float, mat: Material) -> MeshInstance3D:

    var delta_pos := b - a
    var seg_len := delta_pos.length()

    var mesh := CylinderMesh.new()

    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = seg_len
    mesh.radial_segments = 8

    var instance := MeshInstance3D.new()

    instance.mesh = mesh
    instance.material_override = mat
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    parent.add_child(instance)

    instance.position = (a + b) * 0.5

    var dir := delta_pos / maxf(seg_len, 0.001)

    if dir.dot(Vector3.UP) < -0.999:
        instance.basis = Basis(Vector3.RIGHT, PI)
    else:
        instance.basis = Basis(Quaternion(Vector3.UP, dir))

    return instance


func _hp_bar_text(hp: float, max_hp: float) -> String:

    var filled := clampi(int(ceil(hp / max_hp * 10.0)), 0, 10)

    return "[" + "=".repeat(filled) + "-".repeat(10 - filled) + "]"


func _build_orion() -> void:

    orion_root = Node3D.new()
    orion_root.name = "Orion"
    orion_root.visible = orion_unlocked

    nebula_root.add_child(orion_root)

    orion_stars.clear()
    orion_lines.clear()

    var index := {}

    var defs := _orion_defs()

    for n in range(defs.size()):

        var def: Dictionary = defs[n]

        var color: Color = def["color"]
        var radius: float = def["radius"]

        var pos := _orion_star_pos(def)

        var node := Node3D.new()

        orion_root.add_child(node)
        node.position = pos

        var core_mat := StandardMaterial3D.new()

        core_mat.albedo_color = color
        core_mat.emission_enabled = true
        core_mat.emission = color
        core_mat.emission_energy_multiplier = 6.0

        var core_mesh := SphereMesh.new()

        core_mesh.radius = radius
        core_mesh.height = radius * 2.0
        core_mesh.radial_segments = 32
        core_mesh.rings = 16

        _add_mesh(node, core_mesh, core_mat, Vector3.ZERO)
        _add_atmosphere(node, radius * 2.4, color, 1.6, 2.4, false, node)

        var flare := MeshInstance3D.new()

        flare.mesh = _make_flare(color)
        flare.scale = Vector3.ONE * radius * 20.0
        flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

        node.add_child(flare)

        # Tarcza widoczna, dopóki strażnik żyje

        var shield_mat := StandardMaterial3D.new()

        shield_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        shield_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        shield_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        shield_mat.albedo_color = Color(color.r, color.g, color.b, 0.16)

        var shield_mesh := SphereMesh.new()

        shield_mesh.radius = radius * 2.8
        shield_mesh.height = radius * 5.6
        shield_mesh.radial_segments = 32
        shield_mesh.rings = 16

        var shield := _add_mesh(node, shield_mesh, shield_mat, Vector3.ZERO)
        shield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

        # Złoty pierścień zdobytej gwiazdy (zwrócony w stronę gracza)

        var ring_mat := StandardMaterial3D.new()

        ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        ring_mat.albedo_color = Color(1.0, 0.85, 0.3)

        var ring_mesh := TorusMesh.new()

        ring_mesh.inner_radius = radius * 2.9
        ring_mesh.outer_radius = radius * 3.1

        var ring := _add_mesh(node, ring_mesh, ring_mat, Vector3.ZERO, Vector3(0, 0, 90))
        ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        ring.visible = false

        var label := Label3D.new()

        label.font_size = 64
        label.pixel_size = clampf(pos.distance_to(ORION_ORIGIN) / 6000.0, 3.0, 12.0)
        label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        label.no_depth_test = true
        label.outline_size = 12
        label.modulate = color.lerp(Color.WHITE, 0.5)
        label.position = Vector3(0.0, radius * 3.6, 0.0)

        node.add_child(label)

        # Strażnik gwiazdy

        var elite := bool(def["elite"])
        var guard := _build_guardian(color, elite)

        var guard_node: Node3D = guard["node"]

        var direction := 1.0

        if n % 2 == 1:
            direction = -1.0

        orion_stars.append({
            "id": str(def["id"]),
            "name": str(def["name"]),
            "color": color,
            "radius": radius,
            "ly": float(def["ly"]),
            "node": node,
            "flare": flare,
            "shield": shield,
            "ring": ring,
            "label": label,
            "claimed": false,
            "free": false,
            "g_node": guard_node,
            "g_body_mat": guard["body_mat"],
            "g_eye_mat": guard["eye_mat"],
            "g_rings": guard["rings"],
            "g_label": guard["label"],
            "g_type": str(def["type"]),
            "g_alive": false,
            "g_max": float(def["hp"]),
            "g_hp": float(def["hp"]),
            "g_orbit": radius + 450.0 + (100.0 if elite else 0.0),
            "g_speed": (0.28 + 0.03 * float(n % 4)) * direction,
            "g_angle": float(n) * 1.1,
            "g_hit": 133.0 if not elite else 166.0,
            "g_shot_speed": 600.0 if elite else 520.0,
            "g_dmg": 11.0 if elite else 8.0,
            "g_timer": 3.0,
            "g_cd": 2.0,
            "g_burst": 0,
            "g_burst_t": 0.0,
            "g_alt": false,
            "g_flash": 0.0,
            "g_reward": GUARD_REWARD * (2 if elite else 1)
        })

        index[str(def["id"])] = n

    # Linie gwiazdozbioru

    for pair in _orion_line_pairs():

        var ia: int = index[pair[0]]
        var ib: int = index[pair[1]]

        var star_a: Dictionary = orion_stars[ia]
        var star_b: Dictionary = orion_stars[ib]

        var node_a: Node3D = star_a["node"]
        var node_b: Node3D = star_b["node"]

        var line_mat := StandardMaterial3D.new()

        line_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        line_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        line_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        line_mat.albedo_color = Color(0.45, 0.65, 1.0, 0.35)

        _make_line(orion_root, node_a.position, node_b.position, 55.0, line_mat)

        orion_lines.append({"a": ia, "b": ib, "mat": line_mat})

    _reset_guardians()


func _build_guardian(color: Color, elite: bool) -> Dictionary:

    var s := 1.3 if elite else 1.0

    var node := Node3D.new()

    orion_root.add_child(node)

    var body_mat := StandardMaterial3D.new()

    body_mat.albedo_color = Color(0.12, 0.1, 0.16)
    body_mat.metallic = 0.6
    body_mat.roughness = 0.4
    body_mat.emission_enabled = true
    body_mat.emission = color
    body_mat.emission_energy_multiplier = 0.5

    _sphere(node, 70.0 * s, body_mat, Vector3.ZERO)

    var eye_mat := StandardMaterial3D.new()

    eye_mat.albedo_color = color
    eye_mat.emission_enabled = true
    eye_mat.emission = color
    eye_mat.emission_energy_multiplier = 3.0

    _sphere(node, 30.0 * s, eye_mat, Vector3(0.0, 0.0, -62.0 * s))

    var spike_mesh := CylinderMesh.new()

    spike_mesh.top_radius = 0.0
    spike_mesh.bottom_radius = 14.0 * s
    spike_mesh.height = 70.0 * s

    _add_mesh(node, spike_mesh, body_mat, Vector3(95.0 * s, 0, 0), Vector3(0, 0, -90))
    _add_mesh(node, spike_mesh, body_mat, Vector3(-95.0 * s, 0, 0), Vector3(0, 0, 90))
    _add_mesh(node, spike_mesh, body_mat, Vector3(0, 95.0 * s, 0), Vector3.ZERO)
    _add_mesh(node, spike_mesh, body_mat, Vector3(0, -95.0 * s, 0), Vector3(180, 0, 0))

    var ring_mat := StandardMaterial3D.new()

    ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    ring_mat.albedo_color = color

    var rings: Array[Node3D] = []

    for k in range(2):

        var pivot := Node3D.new()

        node.add_child(pivot)

        pivot.rotation_degrees = Vector3(0, 0, 60.0 * float(k))

        var ring_mesh := TorusMesh.new()

        ring_mesh.inner_radius = 118.0 * s
        ring_mesh.outer_radius = 128.0 * s

        _add_mesh(pivot, ring_mesh, ring_mat, Vector3.ZERO)

        rings.append(pivot)

    var flare := MeshInstance3D.new()

    flare.mesh = _make_flare(color)
    flare.scale = Vector3.ONE * 650.0 * s
    flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    node.add_child(flare)

    var label := Label3D.new()

    label.font_size = 48
    label.pixel_size = 2.4
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.no_depth_test = true
    label.outline_size = 10
    label.modulate = Color(1.0, 0.85, 0.85)
    label.position = Vector3(0.0, 230.0 * s, 0.0)

    node.add_child(label)

    node.visible = false

    return {"node": node, "body_mat": body_mat, "eye_mat": eye_mat, "rings": rings, "label": label}


func _refresh_orion_star(i: int) -> void:

    var s: Dictionary = orion_stars[i]

    var claimed := bool(s["claimed"])
    var guarded := bool(s["g_alive"])

    var shield: MeshInstance3D = s["shield"]
    var ring: MeshInstance3D = s["ring"]
    var label: Label3D = s["label"]

    shield.visible = guarded
    ring.visible = claimed

    if claimed:
        label.text = "%s  (%d lat św.)\nZDOBYTA" % [s["name"], int(s["ly"])]
    elif guarded:
        label.text = "%s  (%d lat św.)\nCHRONIONA PRZEZ STRAŻNIKA" % [s["name"], int(s["ly"])]
    else:
        label.text = "%s  (%d lat św.)\nWLEĆ W GWIAZDĘ!" % [s["name"], int(s["ly"])]

    var guard_label: Label3D = s["g_label"]

    guard_label.text = "STRAŻNIK %s\n%s" % [s["name"], _hp_bar_text(float(s["g_hp"]), float(s["g_max"]))]


func _refresh_orion_lines() -> void:

    for line in orion_lines:

        var a: Dictionary = orion_stars[int(line["a"])]
        var b: Dictionary = orion_stars[int(line["b"])]

        var mat: StandardMaterial3D = line["mat"]

        if bool(a["claimed"]) and bool(b["claimed"]):
            mat.albedo_color = Color(1.0, 0.85, 0.3, 0.7)
        else:
            mat.albedo_color = Color(0.45, 0.65, 1.0, 0.35)


func _reset_guardians() -> void:

    if orion_stars.is_empty():
        return

    for i in range(orion_stars.size()):

        var s: Dictionary = orion_stars[i]

        var claimed := orion_claimed.has(str(s["id"]))
        var guard_on := orion_unlocked and not claimed

        s["claimed"] = claimed
        s["free"] = false
        s["g_alive"] = guard_on
        s["g_hp"] = s["g_max"]
        s["g_timer"] = 3.0 + 0.3 * float(i)
        s["g_burst"] = 0
        s["g_flash"] = 0.0

        var guard_node: Node3D = s["g_node"]

        guard_node.visible = guard_on

        _refresh_orion_star(i)

    if orion_root != null:
        orion_root.visible = orion_unlocked

    _refresh_orion_lines()


func _unlock_orion() -> void:

    if orion_unlocked:
        return

    orion_unlocked = true

    if orion_holo_root != null:
        orion_holo_root.visible = true

    _reset_guardians()
    _refresh_orion_hologram()

    if in_nebula:
        nebula_marker_mode = 2

    _save_progress()


func _hit_guardian(i: int, hit_pos: Vector3) -> void:

    var s: Dictionary = orion_stars[i]

    s["g_hp"] = maxf(float(s["g_hp"]) - _blaster_damage(), 0.0)
    s["g_flash"] = 1.0

    _spawn_burst(hit_pos, Color(0.6, 1.0, 1.0), 45.0, 0.2)

    var guard_label: Label3D = s["g_label"]

    guard_label.text = "STRAŻNIK %s\n%s" % [s["name"], _hp_bar_text(float(s["g_hp"]), float(s["g_max"]))]

    if float(s["g_hp"]) <= 0.0:
        _guardian_defeated(i)


func _guardian_defeated(i: int) -> void:

    var s: Dictionary = orion_stars[i]

    var guard_node: Node3D = s["g_node"]
    var pos := guard_node.global_position

    s["g_alive"] = false
    s["free"] = true

    guard_node.visible = false

    _spawn_burst(pos, s["color"], 600.0, 0.9)
    _spawn_burst(pos, Color(1.0, 0.9, 0.7), 300.0, 0.6)

    money += int(s["g_reward"])

    _refresh_orion_star(i)
    _update_counters()
    _save_progress()

    _gain("STRAŻNIK POKONANY!  +$%d   WLEĆ W GWIAZDĘ %s" % [int(s["g_reward"]), s["name"]])


func _check_orion_stars(center: Vector3) -> void:

    if not orion_unlocked or orion_stars.is_empty():
        return

    var pickup := _stat("pickup")

    for i in range(orion_stars.size()):

        var s: Dictionary = orion_stars[i]

        if bool(s["claimed"]) or not bool(s["free"]):
            continue

        var node: Node3D = s["node"]

        if node.global_position.distance_to(center) < float(s["radius"]) * 0.9 + pickup:
            _claim_orion_star(i)


func _claim_orion_star(i: int) -> void:

    var s: Dictionary = orion_stars[i]

    var node: Node3D = s["node"]

    orion_claimed[str(s["id"])] = true

    s["claimed"] = true
    s["free"] = false

    money += ORION_STAR_REWARD

    _spawn_burst(node.global_position, s["color"], float(s["radius"]) * 5.0, 1.2)

    _refresh_orion_star(i)
    _refresh_orion_lines()
    _refresh_orion_hologram()

    var total := orion_claimed.size()

    _gain("+$%d   GWIAZDA %s   (%d/%d)" % [ORION_STAR_REWARD, s["name"], total, ORION_STAR_COUNT])

    if total >= ORION_STAR_COUNT and not orion_rewarded:

        orion_rewarded = true
        money += ORION_COMPLETE_REWARD

        _toast(
            "GWIAZDOZBIÓR ORIONA KOMPLETNY!\nZebrałeś wszystkie %d gwiazd.   +$%d\nHologram Oriona świeci teraz w pełni nad bazą." % [ORION_STAR_COUNT, ORION_COMPLETE_REWARD],
            12.0
        )

    _update_counters()
    _save_progress()


func _guard_fire(i: int, gpos: Vector3) -> void:

    var s: Dictionary = orion_stars[i]

    var speed := float(s["g_shot_speed"])
    var dmg := float(s["g_dmg"])

    var target := _boss_lead_target(gpos, speed)
    var aim := (target - gpos).normalized()

    var kind := str(s["g_type"])

    if kind == "mix":

        kind = "homing"

        if bool(s["g_alt"]):
            kind = "fan"

        s["g_alt"] = not bool(s["g_alt"])

    match kind:

        "fan":

            var pair := _boss_side_axes(aim)
            var side: Vector3 = pair[0]

            for k in range(3):

                var point := target + side * (float(k) - 1.0) * 110.0

                _spawn_boss_shot(gpos, (point - gpos).normalized() * speed, false, 0.6, dmg)

            s["g_cd"] = 2.8

        "homing":

            _spawn_boss_shot(gpos, aim * 340.0, true, 0.7, dmg - 1.0)

            s["g_cd"] = 3.4

        "burst":

            _spawn_boss_shot(gpos, aim * speed, false, 0.6, dmg)

            s["g_burst"] = 2
            s["g_burst_t"] = 0.2
            s["g_cd"] = 2.6

        _:

            _spawn_boss_shot(gpos, aim * speed, false, 0.6, dmg)

            s["g_cd"] = 1.9

    s["g_timer"] = float(s["g_cd"])


func _update_guardians(delta: float) -> void:

    if not in_nebula or not orion_unlocked or orion_stars.is_empty():
        return

    orion_time += delta

    var ship := _ship_center()

    for i in range(orion_stars.size()):

        var s: Dictionary = orion_stars[i]

        var star_node: Node3D = s["node"]
        var star_pos := star_node.global_position

        # Wolna gwiazda pulsuje, żeby było ją widać z daleka

        var flare: MeshInstance3D = s["flare"]

        var pulse := 1.0

        if bool(s["free"]):
            pulse = 1.0 + 0.25 * sin(orion_time * 4.0)

        flare.scale = Vector3.ONE * float(s["radius"]) * 20.0 * pulse

        if not bool(s["g_alive"]):
            continue

        # Strażnik krąży wokół gwiazdy i patrzy na statek

        s["g_angle"] = float(s["g_angle"]) + delta * float(s["g_speed"])

        var a: float = s["g_angle"]
        var orbit: float = s["g_orbit"]

        var gpos := star_pos + Vector3(cos(a) * orbit, sin(a * 1.7) * orbit * 0.35, sin(a) * orbit)

        var guard_node: Node3D = s["g_node"]

        guard_node.global_position = gpos

        var to_ship := ship - gpos
        var dist := to_ship.length()

        if dist > 1.0:

            var look_dir := to_ship / dist
            var up_vector := Vector3.UP

            if absf(look_dir.y) > 0.99:
                up_vector = Vector3.RIGHT

            guard_node.global_basis = Basis.looking_at(look_dir, up_vector)

        var rings: Array = s["g_rings"]

        for k in range(rings.size()):

            var ring_pivot: Node3D = rings[k]
            ring_pivot.rotate_y(delta * (1.5 + float(k)))

        # Błysk po trafieniu i ostrzeżenie przed strzałem

        s["g_flash"] = maxf(float(s["g_flash"]) - delta * 4.0, 0.0)

        var body_mat: StandardMaterial3D = s["g_body_mat"]
        var eye_mat: StandardMaterial3D = s["g_eye_mat"]

        body_mat.emission_energy_multiplier = 0.5 + 4.0 * float(s["g_flash"])

        var eye_energy := 3.0

        if state == State.FLYING and dist < GUARD_AGGRO:

            s["g_timer"] = float(s["g_timer"]) - delta

            var timer: float = s["g_timer"]

            if timer < 0.7:
                eye_energy = 3.0 + (1.0 - maxf(timer, 0.0) / 0.7) * 9.0

            if timer <= 0.0:
                _guard_fire(i, gpos)

            if int(s["g_burst"]) > 0:

                s["g_burst_t"] = float(s["g_burst_t"]) - delta

                if float(s["g_burst_t"]) <= 0.0:

                    s["g_burst"] = int(s["g_burst"]) - 1
                    s["g_burst_t"] = 0.2

                    var burst_target := _boss_lead_target(gpos, float(s["g_shot_speed"]))

                    _spawn_boss_shot(
                        gpos,
                        (burst_target - gpos).normalized() * float(s["g_shot_speed"]),
                        false, 0.6, float(s["g_dmg"])
                    )

        eye_mat.emission_energy_multiplier = eye_energy


# ============================================================
# HOLOGRAM ORIONA NAD BAZĄ (pokazuje postęp zbierania gwiazd)
# ============================================================

func _create_orion_hologram() -> void:

    orion_holo_root = Node3D.new()
    orion_holo_root.name = "OrionHologram"
    orion_holo_root.position = Vector3(0, 9.2, 19)
    orion_holo_root.visible = orion_unlocked

    add_child(orion_holo_root)

    var unit := 0.9
    var defs := _orion_defs()
    var index := {}

    orion_holo_stars.clear()
    orion_holo_mats.clear()
    orion_holo_lines.clear()

    for n in range(defs.size()):

        var def: Dictionary = defs[n]

        # Gracz patrzy w stronę +Z, więc oś X mapy jest tu odwrócona

        var sky := _orion_sky_xy(def)
        var pos := Vector3(-sky.x * unit, sky.y * unit, 0.0)

        var mat := StandardMaterial3D.new()

        mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        mat.albedo_color = Color(0.25, 0.3, 0.4)

        var mesh := SphereMesh.new()

        mesh.radius = 0.16 + float(def["radius"]) / 1500.0
        mesh.height = mesh.radius * 2.0
        mesh.radial_segments = 16
        mesh.rings = 8

        var star := _add_mesh(orion_holo_root, mesh, mat, pos)

        star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

        orion_holo_stars.append(star)
        orion_holo_mats.append(mat)

        index[str(def["id"])] = n

    for pair in _orion_line_pairs():

        var ia: int = index[pair[0]]
        var ib: int = index[pair[1]]

        var line_mat := StandardMaterial3D.new()

        line_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        line_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        line_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        line_mat.albedo_color = Color(0.3, 0.4, 0.6, 0.4)

        _make_line(orion_holo_root, orion_holo_stars[ia].position, orion_holo_stars[ib].position, 0.04, line_mat)

        orion_holo_lines.append({"a": ia, "b": ib, "mat": line_mat})

    orion_holo_label = Label3D.new()

    orion_holo_label.font_size = 56
    orion_holo_label.pixel_size = 0.01
    orion_holo_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    orion_holo_label.outline_size = 10
    orion_holo_label.modulate = Color(0.6, 0.8, 1.0)
    orion_holo_label.position = Vector3(0.0, -4.6, 0.0)

    orion_holo_root.add_child(orion_holo_label)

    _refresh_orion_hologram()


func _refresh_orion_hologram() -> void:

    if orion_holo_root == null:
        return

    orion_holo_root.visible = orion_unlocked

    var defs := _orion_defs()

    for n in range(defs.size()):

        var def: Dictionary = defs[n]

        var mat: StandardMaterial3D = orion_holo_mats[n]

        if orion_claimed.has(str(def["id"])):
            mat.albedo_color = def["color"]
        else:
            mat.albedo_color = Color(0.25, 0.3, 0.4)

    for line in orion_holo_lines:

        var a_id := str(defs[int(line["a"])]["id"])
        var b_id := str(defs[int(line["b"])]["id"])

        var line_mat: StandardMaterial3D = line["mat"]

        if orion_claimed.has(a_id) and orion_claimed.has(b_id):
            line_mat.albedo_color = Color(1.0, 0.85, 0.3, 0.8)
        else:
            line_mat.albedo_color = Color(0.3, 0.4, 0.6, 0.4)

    orion_holo_label.text = "ORION  %d/%d" % [orion_claimed.size(), ORION_STAR_COUNT]


# ============================================================
# KAPITAN TYMON (rozbity na Makemake, daje blaster Mk II)
# ============================================================

func _blaster_damage() -> float:

    if blaster_level >= 1:
        return BOLT_DAMAGE * 1.75

    return BOLT_DAMAGE


func _blaster_cooldown() -> float:

    if blaster_level >= 1:
        return BLASTER_COOLDOWN * 0.65

    return BLASTER_COOLDOWN


func _create_tymon() -> void:

    tymon = Node3D.new()
    tymon.name = "KapitanTymon"
    tymon.visible = false

    add_child(tymon)

    var suit_mat := _material(Color(0.92, 0.5, 0.12))
    var white_mat := _material(Color(0.92, 0.92, 0.95))
    var visor_mat := _material(Color(0.1, 0.18, 0.3))

    visor_mat.metallic = 0.8
    visor_mat.roughness = 0.15

    var body := StaticBody3D.new()
    tymon.add_child(body)

    tymon_collision = CollisionShape3D.new()

    var capsule := CapsuleShape3D.new()

    capsule.radius = 0.45
    capsule.height = 1.9

    tymon_collision.shape = capsule
    tymon_collision.position.y = 0.95
    tymon_collision.disabled = true

    body.add_child(tymon_collision)

    var torso_mesh := CapsuleMesh.new()

    torso_mesh.radius = 0.44
    torso_mesh.height = 1.25

    _add_mesh(tymon, torso_mesh, suit_mat, Vector3(0, 1.15, 0))

    _box(tymon, Vector3(0.46, 0.34, 0.06), white_mat, Vector3(0, 1.45, -0.42))
    _box(tymon, Vector3(0.6, 0.8, 0.3), white_mat, Vector3(0, 1.3, 0.45))

    _sphere(tymon, 0.38, white_mat, Vector3(0, 1.98, 0))
    _sphere(tymon, 0.3, visor_mat, Vector3(0, 1.99, -0.17))

    _cylinder(tymon, 0.015, 0.5, dark_mat, Vector3(0.22, 2.5, 0.05))
    _sphere(tymon, 0.05, _material(Color(1.0, 0.1, 0.1), true), Vector3(0.22, 2.77, 0.05))

    for i in range(2):

        var side := -1.0 if i == 0 else 1.0

        var arm := Node3D.new()
        arm.position = Vector3(side * 0.58, 1.66, 0)

        tymon.add_child(arm)

        _box(arm, Vector3(0.24, 0.85, 0.24), suit_mat, Vector3(0, -0.4, 0))
        _sphere(arm, 0.14, white_mat, Vector3(0, -0.88, 0))

        if i == 1:
            tymon_arm = arm

    for i in range(2):

        var side2 := -1.0 if i == 0 else 1.0

        var leg := Node3D.new()
        leg.position = Vector3(side2 * 0.22, 0.75, 0)

        tymon.add_child(leg)

        _box(leg, Vector3(0.28, 0.65, 0.3), suit_mat, Vector3(0, -0.33, 0))
        _box(leg, Vector3(0.32, 0.18, 0.44), white_mat, Vector3(0, -0.66, -0.06))

    # Obóz: rozbita kapsuła, skrzynia, lampa i flaga

    var pod_mesh := CylinderMesh.new()

    pod_mesh.top_radius = 0.9
    pod_mesh.bottom_radius = 1.3
    pod_mesh.height = 3.4

    _add_mesh(tymon, pod_mesh, metal_mat, Vector3(4.5, 1.0, -2.0), Vector3(0, 0, 72))
    _box(tymon, Vector3(1.0, 0.5, 1.4), orange_mat, Vector3(3.2, 0.25, -0.8))
    _solid_box_child(tymon, Vector3(1.0, 1.0, 1.0), _material(Color(0.5, 0.36, 0.2)), Vector3(-2.2, 0.5, -1.2))

    var lamp_mat := _material(Color(1.0, 0.9, 0.6), true)

    _cylinder(tymon, 0.04, 2.4, dark_mat, Vector3(1.8, 1.2, 1.6))
    _sphere(tymon, 0.22, lamp_mat, Vector3(1.8, 2.5, 1.6))

    var lamp_light := OmniLight3D.new()

    lamp_light.position = Vector3(1.8, 2.5, 1.6)
    lamp_light.light_color = Color(1.0, 0.85, 0.6)
    lamp_light.light_energy = 1.5
    lamp_light.omni_range = 14.0

    tymon.add_child(lamp_light)

    _cylinder(tymon, 0.04, 3.0, dark_mat, Vector3(-3.4, 1.5, 1.0))
    _box(tymon, Vector3(1.1, 0.7, 0.04), _material(Color(0.85, 0.15, 0.15)), Vector3(-2.85, 2.7, 1.0))

    var name_label := Label3D.new()

    name_label.text = "KAPITAN TYMON"
    name_label.font_size = 56
    name_label.pixel_size = 0.006
    name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    name_label.modulate = Color(1.0, 0.75, 0.3)
    name_label.outline_size = 10
    name_label.position = Vector3(0, 3.1, 0)

    tymon.add_child(name_label)


func _solid_box_child(parent: Node3D, size: Vector3, mat: Material, pos: Vector3) -> void:

    var body := StaticBody3D.new()
    body.position = pos

    parent.add_child(body)

    _box(body, size, mat, Vector3.ZERO)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()

    shape.size = size
    collision.shape = shape

    body.add_child(collision)


func _set_tymon_active(active: bool) -> void:

    if tymon == null:
        return

    tymon.visible = active
    tymon_collision.disabled = not active

    if active:

        tymon.global_position = SURFACE_CENTER + Vector3(-9.0, 0.0, -7.0)
        tymon.rotation.y = PI * 0.25


func _distance_to_tymon() -> float:

    var a := player.global_position
    var b := tymon.global_position

    return Vector2(a.x - b.x, a.z - b.z).length()


func _animate_tymon(delta: float) -> void:

    if tymon == null or not tymon.visible or player == null:
        return

    tymon_time += delta

    var to_player := player.global_position - tymon.global_position
    to_player.y = 0.0

    var near := to_player.length() < 14.0

    var arm_target := 0.15

    if near:

        tymon.rotation.y = lerp_angle(tymon.rotation.y, atan2(-to_player.x, -to_player.z), delta * 5.0)

        arm_target = 2.5 + sin(tymon_time * 6.0) * 0.3

    tymon_arm.rotation.x = lerpf(tymon_arm.rotation.x, arm_target, minf(delta * 8.0, 1.0))


func _surface_interact() -> void:

    if tymon != null and tymon.visible and _distance_to_tymon() < 4.5:
        _begin_tymon()
    else:
        _try_leave_surface()


func _begin_tymon() -> void:

    dialogue_steps.clear()

    if blaster_level < 1:

        dialogue_steps.append("Czy to... żywy człowiek?! Jestem kapitan Tymon. Rozbiłem się na Makemake wiele lat temu i od tamtej pory naprawiam stary nadajnik.")
        dialogue_steps.append("Makemake to planeta karłowata w Pasie Kuipera, daleko za Plutonem. Nazwę wzięła od boga stworzenia ludu Rapa Nui z Wyspy Wielkanocnej.")
        dialogue_steps.append("Adam Cię przysłał? Stary wyga! Skoro dotarłeś aż tutaj, zasługujesz na coś specjalnego.")
        dialogue_steps.append("Oto BLASTER MK II! Zadaje o 75% więcej obrażeń, strzela szybciej, a jego pociski świecą złotem. Jest już Twój!")
        dialogue_steps.append("W Mgławicy Oriona celuj w oko Cyklopa i zestrzeliwuj fioletowe pociski naprowadzające. Powodzenia, astronauto!")

        tymon_give_index = 3

    else:

        dialogue_steps.append("Jak sprawuje się Blaster Mk II? Leć do Mgławicy Oriona i pokaż strażnikom gwiazd, kto tu rządzi!")
        dialogue_steps.append("A wiesz, że Makemake odkryto w 2005 roku? Ukrywała się wśród lodowych ciał na skraju Układu Słonecznego.")

        tymon_give_index = -1

    dialogue_speaker = "KAPITAN TYMON"

    state = State.TYMON

    player.velocity = Vector3.ZERO

    crosshair.visible = false
    dialogue_panel.visible = true

    dialogue_index = 0
    _show_dialogue_step()

    status_label.text = "ROZMOWA Z KAPITANEM TYMONEM"


func _tymon_advance() -> void:

    if _dialogue_is_typing():

        dialogue_typing = float(dialogue_text.text.length())
        dialogue_text.visible_characters = -1
        return

    dialogue_index += 1

    if dialogue_index >= dialogue_steps.size():
        _end_tymon()
        return

    if dialogue_index == tymon_give_index and blaster_level < 1:
        _give_blaster()

    _show_dialogue_step()


func _give_blaster() -> void:

    blaster_level = 1

    _save_progress()

    _toast(
        "OTRZYMAŁEŚ BLASTER MK II!  +75% obrażeń, szybsze strzały i złote pociski. Użyjesz go w Mgławicy Oriona.",
        9.0
    )


func _end_tymon() -> void:

    state = State.SURFACE

    dialogue_panel.visible = false
    dialogue_speaker = "KAPITAN ADAM"

    crosshair.visible = true


func _update_tymon(delta: float) -> void:

    if _dialogue_is_typing():

        dialogue_typing += delta * 55.0
        dialogue_text.visible_characters = int(dialogue_typing)

    else:

        dialogue_text.visible_characters = -1


# ============================================================
# TELESKOP W BAZIE: OBSERWACJA WIELU GWIAZDOZBIORÓW
# ============================================================

func _sky_data() -> Array:

    # Gwiazdy: [nazwa, rektascensja (stopnie), deklinacja (stopnie), jasność]

    return [
        {"id": "orion", "name": "ORION", "latin": "Orion",
         "fact": "Orion to myśliwy z mitologii greckiej. W jego „mieczu” widać Wielką Mgławicę w Orionie, 1344 lata świetlne stąd. Betelgeza to czerwony nadolbrzym, a Rigel niebieski.",
         "stars": [["Betelgeza", 88.79, 7.41, 0.5], ["Rigel", 78.63, -8.20, 0.13], ["Bellatriks", 81.28, 6.35, 1.64],
                   ["Alnitak", 85.19, -1.94, 1.77], ["Alnilam", 84.05, -1.20, 1.69], ["Mintaka", 83.00, -0.30, 2.23],
                   ["Saiph", 86.94, -9.67, 2.07], ["Meissa", 83.78, 9.93, 3.39]],
         "lines": [["Meissa", "Betelgeza"], ["Meissa", "Bellatriks"], ["Betelgeza", "Alnitak"], ["Bellatriks", "Mintaka"],
                   ["Alnitak", "Alnilam"], ["Alnilam", "Mintaka"], ["Alnitak", "Saiph"], ["Mintaka", "Rigel"]]},
        {"id": "wielka_niedzwiedzica", "name": "WIELKA NIEDŹWIEDZICA", "latin": "Ursa Major",
         "fact": "Siedem jasnych gwiazd tworzy Wielki Wóz. Dwie skrajne gwiazdy kubka wskazują Gwiazdę Polarną.",
         "stars": [["Dubhe", 165.93, 61.75, 1.79], ["Merak", 165.46, 56.38, 2.37], ["Fekda", 178.46, 53.69, 2.44],
                   ["Megrez", 183.86, 57.03, 3.31], ["Alioth", 193.51, 55.96, 1.77], ["Mizar", 200.98, 54.93, 2.27],
                   ["Alkaid", 206.89, 49.31, 1.86]],
         "lines": [["Dubhe", "Merak"], ["Merak", "Fekda"], ["Fekda", "Megrez"], ["Megrez", "Dubhe"],
                   ["Megrez", "Alioth"], ["Alioth", "Mizar"], ["Mizar", "Alkaid"]]},
        {"id": "kasjopeja", "name": "KASJOPEJA", "latin": "Cassiopeia",
         "fact": "Pięć jasnych gwiazd układa się w literę W lub M. Kasjopeja leży po przeciwnej stronie Gwiazdy Polarnej niż Wielki Wóz.",
         "stars": [["Caph", 2.29, 59.15, 2.27], ["Szedar", 10.13, 56.54, 2.23], ["Cih", 14.18, 60.72, 2.47],
                   ["Ruchbah", 21.45, 60.24, 2.68], ["Segin", 28.60, 63.67, 3.37]],
         "lines": [["Caph", "Szedar"], ["Szedar", "Cih"], ["Cih", "Ruchbah"], ["Ruchbah", "Segin"]]},
        {"id": "labedz", "name": "ŁABĘDŹ", "latin": "Cygnus",
         "fact": "Nazywany Krzyżem Północy. Deneb leży około 2600 lat świetlnych stąd i mimo to jest jedną z najjaśniejszych gwiazd nieba.",
         "stars": [["Deneb", 310.36, 45.28, 1.25], ["Sadr", 305.56, 40.26, 2.2], ["Albireo", 292.68, 27.96, 3.1],
                   ["Gienah", 311.55, 33.97, 2.48], ["Delta Cyg", 296.24, 45.13, 2.87]],
         "lines": [["Deneb", "Sadr"], ["Sadr", "Albireo"], ["Delta Cyg", "Sadr"], ["Sadr", "Gienah"]]},
        {"id": "lutnia", "name": "LUTNIA", "latin": "Lyra",
         "fact": "Mały gwiazdozbiór z Wegą, piątą najjaśniejszą gwiazdą nocnego nieba, oddaloną zaledwie o 25 lat świetlnych.",
         "stars": [["Wega", 279.23, 38.78, 0.03], ["Zeta Lyr", 281.19, 37.60, 4.36], ["Delta Lyr", 283.63, 36.90, 4.30],
                   ["Sulafat", 284.74, 32.69, 3.25], ["Szeliak", 282.52, 33.36, 3.52]],
         "lines": [["Wega", "Zeta Lyr"], ["Zeta Lyr", "Delta Lyr"], ["Delta Lyr", "Sulafat"],
                   ["Sulafat", "Szeliak"], ["Szeliak", "Zeta Lyr"]]},
        {"id": "skorpion", "name": "SKORPION", "latin": "Scorpius",
         "fact": "Czerwony nadolbrzym Antares w jego sercu jest setki razy większy od Słońca. Ogon Skorpiona zakończony jest żądłem z gwiazdami Shaula i Lesath.",
         "stars": [["Antares", 247.35, -26.43, 1.06], ["Akrab", 241.36, -19.81, 2.62], ["Dschubba", 240.08, -22.62, 2.32],
                   ["Sigma Sco", 245.30, -25.59, 2.89], ["Tau Sco", 248.97, -28.22, 2.82], ["Epsilon Sco", 252.54, -34.29, 2.29],
                   ["Mu Sco", 252.97, -38.05, 3.04], ["Sargas", 264.33, -43.00, 1.87], ["Kappa Sco", 265.62, -39.03, 2.41],
                   ["Shaula", 263.40, -37.10, 1.63], ["Lesath", 262.69, -37.30, 2.69]],
         "lines": [["Akrab", "Dschubba"], ["Dschubba", "Sigma Sco"], ["Sigma Sco", "Antares"], ["Antares", "Tau Sco"],
                   ["Tau Sco", "Epsilon Sco"], ["Epsilon Sco", "Mu Sco"], ["Mu Sco", "Sargas"], ["Sargas", "Kappa Sco"],
                   ["Kappa Sco", "Shaula"], ["Shaula", "Lesath"]]},
        {"id": "lew", "name": "LEW", "latin": "Leo",
         "fact": "Regulus oznacza „małego króla”. Sierp Lwa tworzy głowę i grzywę, a trójkąt z Denebolą jego zad.",
         "stars": [["Regulus", 152.09, 11.97, 1.36], ["Eta Leo", 151.83, 16.76, 3.52], ["Algieba", 154.99, 19.84, 2.01],
                   ["Adhafera", 154.17, 23.77, 3.44], ["Rasalas", 148.19, 26.01, 3.88], ["Zosma", 168.53, 20.52, 2.56],
                   ["Denebola", 177.26, 14.57, 2.14], ["Chertan", 168.56, 15.43, 3.34]],
         "lines": [["Regulus", "Eta Leo"], ["Eta Leo", "Algieba"], ["Algieba", "Adhafera"], ["Adhafera", "Rasalas"],
                   ["Algieba", "Zosma"], ["Zosma", "Denebola"], ["Denebola", "Chertan"], ["Chertan", "Regulus"]]},
        {"id": "blizieta", "name": "BLIŹNIĘTA", "latin": "Gemini",
         "fact": "Kastor i Polluks to mitologiczni bracia bliźniacy. Kastor jest w rzeczywistości układem sześciu gwiazd.",
         "stars": [["Polluks", 116.33, 28.03, 1.14], ["Kastor", 113.65, 31.89, 1.58], ["Alhena", 99.43, 16.40, 1.93],
                   ["Mebsuta", 100.98, 25.13, 3.06], ["Tejat", 95.74, 22.51, 2.88], ["Wasat", 110.03, 21.98, 3.53]],
         "lines": [["Kastor", "Mebsuta"], ["Mebsuta", "Tejat"], ["Polluks", "Wasat"], ["Wasat", "Alhena"]]},
        {"id": "byk", "name": "BYK", "latin": "Taurus",
         "fact": "Aldebaran to czerwone „oko byka”. Obok widać gromadę Plejady, czyli Siedem Sióstr, oddaloną o około 440 lat świetlnych.",
         "stars": [["Aldebaran", 68.98, 16.51, 0.85], ["Elnath", 81.57, 28.61, 1.65], ["Zeta Tau", 84.41, 21.14, 3.0],
                   ["Ain", 67.15, 19.18, 3.53], ["Gamma Tau", 64.95, 15.63, 3.65], ["Lambda Tau", 60.17, 12.49, 3.47]],
         "lines": [["Elnath", "Aldebaran"], ["Zeta Tau", "Aldebaran"], ["Aldebaran", "Ain"],
                   ["Aldebaran", "Gamma Tau"], ["Gamma Tau", "Lambda Tau"]]},
        {"id": "wielki_pies", "name": "WIELKI PIES", "latin": "Canis Major",
         "fact": "Zawiera Syriusza, najjaśniejszą gwiazdę nocnego nieba, oddaloną zaledwie o 8,6 lat świetlnych.",
         "stars": [["Syriusz", 101.29, -16.72, -1.46], ["Mirzam", 95.67, -17.96, 1.98], ["Adara", 104.66, -28.97, 1.5],
                   ["Wezen", 107.10, -26.39, 1.84], ["Aludra", 111.02, -29.30, 2.45], ["Furud", 98.76, -30.06, 3.02]],
         "lines": [["Syriusz", "Mirzam"], ["Syriusz", "Wezen"], ["Wezen", "Adara"], ["Wezen", "Aludra"], ["Adara", "Furud"]]},
        {"id": "krzyz_poludnia", "name": "KRZYŻ POŁUDNIA", "latin": "Crux",
         "fact": "Najmniejszy z 88 gwiazdozbiorów, widoczny na południowej półkuli. Jego dłuższe ramię wskazuje kierunek południa.",
         "stars": [["Acrux", 186.65, -63.10, 0.76], ["Mimosa", 191.93, -59.69, 1.25], ["Gacrux", 187.79, -57.11, 1.64],
                   ["Delta Cru", 183.79, -58.75, 2.8]],
         "lines": [["Acrux", "Gacrux"], ["Mimosa", "Delta Cru"]]},
        {"id": "orzel", "name": "ORZEŁ", "latin": "Aquila",
         "fact": "Altair leży 17 lat świetlnych stąd i obraca się wokół własnej osi w niecałe 9 godzin.",
         "stars": [["Altair", 297.70, 8.87, 0.76], ["Tarazed", 296.57, 10.61, 2.72], ["Alshain", 298.83, 6.41, 3.71]],
         "lines": [["Tarazed", "Altair"], ["Altair", "Alshain"]]},
        {"id": "andromeda", "name": "ANDROMEDA", "latin": "Andromeda",
         "fact": "Zawiera Galaktykę Andromedy (M31), odległą o 2,5 miliona lat świetlnych. To najdalszy obiekt widoczny gołym okiem.",
         "stars": [["Alpheratz", 2.10, 29.09, 2.06], ["Mirach", 17.43, 35.62, 2.05], ["Almach", 30.97, 42.33, 2.26]],
         "lines": [["Alpheratz", "Mirach"], ["Mirach", "Almach"]]},
        {"id": "wolarz", "name": "WOLARZ", "latin": "Boötes",
         "fact": "Arktur to czwarta najjaśniejsza gwiazda nocnego nieba, pomarańczowy olbrzym oddalony o 37 lat świetlnych.",
         "stars": [["Arktur", 213.92, 19.18, -0.05], ["Izar", 221.25, 27.07, 2.37], ["Nekkar", 225.49, 40.39, 3.5],
                   ["Seginus", 218.02, 38.31, 3.03], ["Muphrid", 208.67, 17.46, 2.68], ["Rho Boo", 217.96, 30.37, 3.58]],
         "lines": [["Arktur", "Izar"], ["Izar", "Seginus"], ["Seginus", "Nekkar"], ["Seginus", "Rho Boo"],
                   ["Rho Boo", "Arktur"], ["Arktur", "Muphrid"]]},
        {"id": "mala_niedzwiedzica", "name": "MAŁA NIEDŹWIEDZICA", "latin": "Ursa Minor",
         "fact": "Na końcu jej „ogona” świeci Gwiazda Polarna, która prawie nie zmienia położenia na niebie, bo leży niemal dokładnie nad biegunem północnym.",
         "stars": [["Polaris", 37.95, 89.26, 1.98], ["Yildun", 263.05, 86.59, 4.36], ["Epsilon UMi", 251.49, 82.04, 4.23],
                   ["Zeta UMi", 236.01, 77.79, 4.29], ["Eta UMi", 244.38, 75.76, 4.95], ["Pherkad", 230.18, 71.83, 3.05],
                   ["Kochab", 222.68, 74.16, 2.07]],
         "lines": [["Polaris", "Yildun"], ["Yildun", "Epsilon UMi"], ["Epsilon UMi", "Zeta UMi"], ["Zeta UMi", "Eta UMi"],
                   ["Eta UMi", "Pherkad"], ["Pherkad", "Kochab"], ["Kochab", "Zeta UMi"]]}
    ]


func _radec_vec(ra_deg: float, dec_deg: float) -> Vector3:

    var ra := deg_to_rad(ra_deg)
    var dec := deg_to_rad(dec_deg)

    return Vector3(cos(dec) * cos(ra), cos(dec) * sin(ra), sin(dec))


func _build_sky() -> void:

    if sky_built:
        return

    sky_built = true

    sky_stars.clear()
    sky_cons.clear()

    for def in _sky_data():

        var d: Dictionary = def

        var indices := {}
        var sum := Vector3.ZERO
        var first := sky_stars.size()

        for entry in d["stars"]:

            var arr: Array = entry
            var p := _radec_vec(float(arr[1]), float(arr[2]))

            indices[str(arr[0])] = sky_stars.size()

            sky_stars.append({
                "name": str(arr[0]),
                "pos": p,
                "mag": float(arr[3]),
                "color": SKY_COLORS.get(str(arr[0]), Color(0.88, 0.92, 1.0))
            })

            sum += p

        var center := sum.normalized()
        var radius := 0.0

        for k in range(first, sky_stars.size()):

            var sp: Vector3 = sky_stars[k]["pos"]

            radius = maxf(radius, rad_to_deg(acos(clampf(sp.dot(center), -1.0, 1.0))))

        var line_pairs := []

        for pair in d["lines"]:
            line_pairs.append([int(indices[pair[0]]), int(indices[pair[1]])])

        sky_cons.append({
            "id": str(d["id"]),
            "name": str(d["name"]),
            "latin": str(d["latin"]),
            "fact": str(d["fact"]),
            "center": center,
            "radius": radius + 2.0,
            "lines": line_pairs
        })

    # Obiekty głębokiego nieba

    sky_dso.clear()

    sky_dso.append({"name": "Wielka Mgławica w Orionie", "pos": _radec_vec(83.82, -5.39), "size": 1.0, "color": Color(1.0, 0.55, 0.7)})
    sky_dso.append({"name": "Plejady", "pos": _radec_vec(56.75, 24.12), "size": 1.6, "color": Color(0.6, 0.75, 1.0)})
    sky_dso.append({"name": "Galaktyka Andromedy", "pos": _radec_vec(10.68, 41.27), "size": 2.2, "color": Color(0.9, 0.85, 0.7)})

    # Słabsze gwiazdy tła

    var rng := RandomNumberGenerator.new()
    rng.seed = 2024

    sky_bg = PackedVector3Array()
    sky_bg_mag = PackedFloat32Array()

    for k in range(3200):

        var z := rng.randf_range(-1.0, 1.0)
        var a := rng.randf_range(0.0, TAU)
        var r := sqrt(1.0 - z * z)

        sky_bg.append(Vector3(r * cos(a), r * sin(a), z))
        sky_bg_mag.append(3.0 + 3.6 * pow(rng.randf(), 0.55))


func _create_telescope() -> void:

    var c := TELESCOPE_POSITION

    # Trzy nogi statywu

    for i in range(3):

        var a := TAU * float(i) / 3.0

        _make_line(
            self,
            c + Vector3(0, 1.6, 0),
            c + Vector3(cos(a) * 0.9, 0.0, sin(a) * 0.9),
            0.04, metal_mat
        )

    _sphere(self, 0.15, dark_mat, c + Vector3(0, 1.62, 0))

    var pivot := Node3D.new()

    pivot.position = c + Vector3(0, 1.75, 0)
    pivot.rotation_degrees = Vector3(50.0, 20.0, 0.0)

    add_child(pivot)

    var white := _material(Color(0.92, 0.93, 0.96))

    var tube_mesh := CylinderMesh.new()

    tube_mesh.top_radius = 0.2
    tube_mesh.bottom_radius = 0.2
    tube_mesh.height = 1.7

    _add_mesh(pivot, tube_mesh, white, Vector3.ZERO, Vector3(90, 0, 0))

    var ring_mesh := CylinderMesh.new()

    ring_mesh.top_radius = 0.25
    ring_mesh.bottom_radius = 0.25
    ring_mesh.height = 0.35

    _add_mesh(pivot, ring_mesh, metal_mat, Vector3(0, 0, -0.95), Vector3(90, 0, 0))
    _sphere(pivot, 0.17, glass_mat, Vector3(0, 0, -1.1))

    var eye_mesh := CylinderMesh.new()

    eye_mesh.top_radius = 0.05
    eye_mesh.bottom_radius = 0.07
    eye_mesh.height = 0.3

    _add_mesh(pivot, eye_mesh, dark_mat, Vector3(0, 0, 1.0), Vector3(90, 0, 0))

    var finder_mesh := CylinderMesh.new()

    finder_mesh.top_radius = 0.05
    finder_mesh.bottom_radius = 0.05
    finder_mesh.height = 0.6

    _add_mesh(pivot, finder_mesh, dark_mat, Vector3(0, 0.3, -0.2), Vector3(90, 0, 0))

    var label := Label3D.new()

    label.text = "TELESKOP"
    label.font_size = 56
    label.pixel_size = 0.006
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = Color(0.7, 0.85, 1.0)
    label.outline_size = 10
    label.position = c + Vector3(0, 3.2, 0)

    add_child(label)


func _distance_to_telescope() -> float:

    var a := player.global_position

    return Vector2(a.x - TELESCOPE_POSITION.x, a.z - TELESCOPE_POSITION.z).length()


func _create_telescope_ui() -> void:

    telescope_layer = CanvasLayer.new()
    telescope_layer.name = "TelescopeInterface"
    telescope_layer.layer = 8
    telescope_layer.visible = false

    add_child(telescope_layer)

    telescope_view = Control.new()
    telescope_view.mouse_filter = Control.MOUSE_FILTER_IGNORE

    telescope_layer.add_child(telescope_view)

    telescope_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    telescope_view.draw.connect(_draw_telescope)

    # Górny pasek na półprzezroczystej tablicy

    var top_panel := PanelContainer.new()

    var top_style := StyleBoxFlat.new()

    top_style.bg_color = Color(0.0, 0.01, 0.04, 0.78)
    top_style.border_color = Color(0.3, 0.7, 1.0, 0.6)
    top_style.set_border_width_all(1)
    top_style.set_corner_radius_all(10)
    top_style.content_margin_left = 18
    top_style.content_margin_right = 18
    top_style.content_margin_top = 8
    top_style.content_margin_bottom = 8

    top_panel.add_theme_stylebox_override("panel", top_style)
    top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

    telescope_layer.add_child(top_panel)

    top_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 12)
    top_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH

    telescope_title = Label.new()
    telescope_title.add_theme_font_size_override("font_size", 22)
    telescope_title.add_theme_color_override("font_color", Color(0.8, 0.92, 1.0))
    telescope_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    telescope_title.mouse_filter = Control.MOUSE_FILTER_IGNORE

    top_panel.add_child(telescope_title)

    # Dolny opis gwiazdozbioru

    var bottom_panel := PanelContainer.new()

    var bottom_style := StyleBoxFlat.new()

    bottom_style.bg_color = Color(0.01, 0.03, 0.08, 0.85)
    bottom_style.border_color = Color(0.3, 0.7, 1.0, 0.6)
    bottom_style.set_border_width_all(1)
    bottom_style.set_corner_radius_all(12)
    bottom_style.content_margin_left = 24
    bottom_style.content_margin_right = 24
    bottom_style.content_margin_top = 12
    bottom_style.content_margin_bottom = 14

    bottom_panel.add_theme_stylebox_override("panel", bottom_style)
    bottom_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

    telescope_layer.add_child(bottom_panel)

    bottom_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 14)

    telescope_info = Label.new()
    telescope_info.add_theme_font_size_override("font_size", 23)
    telescope_info.add_theme_color_override("font_color", Color(0.93, 0.97, 1.0))
    telescope_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    telescope_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    telescope_info.mouse_filter = Control.MOUSE_FILTER_IGNORE

    bottom_panel.add_child(telescope_info)


func _telescope_ui_scale() -> float:

    # Napisy rosną razem z wysokością okna (od 720 pikseli w górę)

    return clampf(get_viewport().get_visible_rect().size.y / 720.0, 1.0, 2.6)


func _open_telescope() -> void:

    _build_sky()

    state = State.TELESCOPE
    prompt_showing = false

    player.velocity = Vector3.ZERO

    crosshair.visible = false
    telescope_layer.visible = true

    if telescope_goto_active == false and telescope_fov > 60.0:
        telescope_fov = 36.0

    status_label.text = "TELESKOP"

    _toast("Mysz: obracanie nieba. Kółko myszy lub strzałki góra/dół: przybliżenie. Strzałki lewo/prawo lub TAB: następny gwiazdozbiór. V: widok szeroki. F11: pełny ekran. Q lub E: wyjście.", 8.0)


func _close_telescope() -> void:

    state = State.IDLE

    telescope_layer.visible = false
    crosshair.visible = true

    status_label.text = "STATUS: PORZUĆ BAZĘ I ZBIERZ WSZYSTKIE KULE"


func _telescope_pan(relative: Vector2) -> void:

    telescope_goto_active = false

    var view_h := maxf(get_viewport().get_visible_rect().size.y, 100.0)
    var deg_per_px := telescope_fov / (view_h * 0.92)

    telescope_ra -= relative.x * deg_per_px / maxf(cos(deg_to_rad(telescope_dec)), 0.15)
    telescope_dec = clampf(telescope_dec - relative.y * deg_per_px, -88.0, 88.0)
    telescope_ra = fposmod(telescope_ra, 360.0)


func _telescope_zoom(factor: float) -> void:

    telescope_fov = clampf(telescope_fov * factor, 3.0, 70.0)

    if telescope_goto_active:
        telescope_goto.z = telescope_fov


func _telescope_step(direction: int) -> void:

    var count := sky_cons.size()

    telescope_current = (telescope_current + direction + count) % count

    var con: Dictionary = sky_cons[telescope_current]
    var cv: Vector3 = con["center"]

    telescope_goto = Vector3(
        fposmod(rad_to_deg(atan2(cv.y, cv.x)), 360.0),
        rad_to_deg(asin(clampf(cv.z, -1.0, 1.0))),
        clampf(float(con["radius"]) * 2.4, 12.0, 60.0)
    )

    telescope_goto_active = true


func _update_telescope(delta: float) -> void:

    if telescope_goto_active:

        var k := 1.0 - exp(-5.0 * delta)

        telescope_ra = fposmod(
            rad_to_deg(lerp_angle(deg_to_rad(telescope_ra), deg_to_rad(telescope_goto.x), k)),
            360.0
        )
        telescope_dec = lerpf(telescope_dec, telescope_goto.y, k)
        telescope_fov = lerpf(telescope_fov, telescope_goto.z, k)

        if absf(telescope_dec - telescope_goto.y) < 0.05 and absf(telescope_fov - telescope_goto.z) < 0.05:
            telescope_goto_active = false

    _update_telescope_info()

    telescope_view.queue_redraw()


func _update_telescope_info() -> void:

    var f := _radec_vec(telescope_ra, telescope_dec)

    var best := -1
    var best_angle := 999.0

    for i in range(sky_cons.size()):

        var cv: Vector3 = sky_cons[i]["center"]
        var ang := rad_to_deg(acos(clampf(f.dot(cv), -1.0, 1.0)))

        if ang < best_angle:
            best_angle = ang
            best = i

    var con: Dictionary = sky_cons[best]
    var inside := best_angle <= float(con["radius"])

    var ui := _telescope_ui_scale()

    if absf(ui - telescope_ui_last) > 0.01:

        telescope_ui_last = ui

        telescope_title.add_theme_font_size_override("font_size", int(22.0 * ui))
        telescope_info.add_theme_font_size_override("font_size", int(23.0 * ui))

    telescope_title.text = "TELESKOP   |   RA %.1f h   DEK %+.1f°   |   POLE %.0f°   |   OBSERWACJE %d/%d   |   V: widok   F11: pełny ekran" % [
        telescope_ra / 15.0, telescope_dec, telescope_fov, observed_cons.size(), sky_cons.size()
    ]

    if inside:

        var mark := ""

        if observed_cons.has(str(con["id"])):
            mark = "  (zaobserwowany)"

        telescope_info.text = "%s (%s)%s\n%s" % [con["name"], con["latin"], mark, con["fact"]]

        if telescope_fov <= 55.0 and best_angle <= float(con["radius"]) * 0.7 and not observed_cons.has(str(con["id"])):

            observed_cons[str(con["id"])] = true

            _save_progress()

            _toast("ZAOBSERWOWANO: %s  (%d/%d)" % [con["name"], observed_cons.size(), sky_cons.size()], 4.0)

    else:

        telescope_info.text = "Pusty fragment nieba. Najbliższy gwiazdozbiór: %s (%.0f° stąd)" % [con["name"], best_angle]


func _tel_inside(pos: Vector2, center: Vector2, radius: float, size: Vector2, wide: bool, pad: float = 0.0) -> bool:

    if wide:
        return pos.x >= -pad and pos.x <= size.x + pad and pos.y >= -pad and pos.y <= size.y + pad

    return pos.distance_to(center) <= radius + pad


func _tel_text(
    v: Control, font: Font, pos: Vector2, text: String, font_size: int, color: Color,
    align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0
) -> void:

    v.draw_string_outline(font, pos, text, align, width, font_size, maxi(3, int(font_size / 5.0)), Color(0, 0, 0, 0.9))
    v.draw_string(font, pos, text, align, width, font_size, color)


func _draw_telescope() -> void:

    var v := telescope_view
    var size := v.size
    var center := size * 0.5
    var wide := telescope_wide
    var radius := minf(size.x, size.y) * 0.47
    var fov := telescope_fov
    var ui := _telescope_ui_scale()

    if wide:
        v.draw_rect(Rect2(Vector2.ZERO, size), Color(0.008, 0.012, 0.035))
    else:
        v.draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
        v.draw_circle(center, radius, Color(0.008, 0.012, 0.035))

    if not sky_built:
        return

    var ra0 := deg_to_rad(telescope_ra)
    var dec0 := deg_to_rad(telescope_dec)

    var f := Vector3(cos(dec0) * cos(ra0), cos(dec0) * sin(ra0), sin(dec0))
    var e := Vector3(-sin(ra0), cos(ra0), 0.0)
    var n := Vector3(-sin(dec0) * cos(ra0), -sin(dec0) * sin(ra0), cos(dec0))

    var half_view := size.y * 0.5 if wide else radius
    var px_scale := half_view / tan(deg_to_rad(fov * 0.5))
    var size_scale := clampf(pow(60.0 / fov, 0.35), 1.0, 2.2) * (1.0 + 0.25 * (ui - 1.0))
    var font := ThemeDB.fallback_font

    var name_size := int(18.0 * ui)
    var con_size := int(23.0 * ui)

    # Słabsze gwiazdy tła

    for k in range(sky_bg.size()):

        var p := sky_bg[k]
        var cosc := p.dot(f)

        if cosc < 0.1:
            continue

        var pos := Vector2(
            center.x - p.dot(e) / cosc * px_scale,
            center.y - p.dot(n) / cosc * px_scale
        )

        if not _tel_inside(pos, center, radius, size, wide):
            continue

        var mag := sky_bg_mag[k]
        var r := clampf((6.8 - mag) * 0.45 * size_scale, 0.5, 5.0)
        var alpha := clampf(0.3 + (6.2 - mag) * 0.22, 0.2, 0.9)

        v.draw_circle(pos, r, Color(0.82, 0.87, 1.0, alpha))

    # Rzut gwiazd gwiazdozbiorów

    var pts := PackedVector2Array()
    var ok := PackedByteArray()

    pts.resize(sky_stars.size())
    ok.resize(sky_stars.size())

    for i in range(sky_stars.size()):

        var sp: Vector3 = sky_stars[i]["pos"]
        var cs := sp.dot(f)

        if cs >= 0.1:

            pts[i] = Vector2(
                center.x - sp.dot(e) / cs * px_scale,
                center.y - sp.dot(n) / cs * px_scale
            )
            ok[i] = 1

    # Obiekty głębokiego nieba

    for dso in sky_dso:

        var dp: Vector3 = dso["pos"]
        var dc := dp.dot(f)

        if dc < 0.1:
            continue

        var dpos := Vector2(
            center.x - dp.dot(e) / dc * px_scale,
            center.y - dp.dot(n) / dc * px_scale
        )

        if not _tel_inside(dpos, center, radius, size, wide, 40.0):
            continue

        var base: Color = dso["color"]
        var dr := maxf(float(dso["size"]) * px_scale * 0.0175, 6.0)

        for layer in range(4):

            var lr := dr * (1.0 - 0.2 * float(layer))

            v.draw_circle(dpos, lr, Color(base.r, base.g, base.b, 0.08))

        if fov < 45.0:
            _tel_text(v, font, dpos + Vector2(dr + 6.0, 5.0), str(dso["name"]), name_size, Color(base.r, base.g, base.b, 0.95))

    # Linie gwiazdozbiorów

    for ci in range(sky_cons.size()):

        var con: Dictionary = sky_cons[ci]

        var line_color := Color(0.35, 0.55, 0.95, 0.45)

        if ci == telescope_current:
            line_color = Color(0.55, 0.8, 1.0, 0.85)

        for pair in con["lines"]:

            var ia: int = pair[0]
            var ib: int = pair[1]

            if ok[ia] == 1 and ok[ib] == 1:
                v.draw_line(pts[ia], pts[ib], line_color, 1.5 * minf(ui, 2.0), true)

    # Gwiazdy gwiazdozbiorów i ich nazwy

    for i in range(sky_stars.size()):

        if ok[i] == 0:
            continue

        var star: Dictionary = sky_stars[i]
        var spos := pts[i]

        if not _tel_inside(spos, center, radius, size, wide):
            continue

        var smag := float(star["mag"])
        var scol: Color = star["color"]
        var sr := clampf((5.6 - smag) * 0.9 * size_scale, 1.6, 14.0)

        v.draw_circle(spos, sr * 2.4, Color(scol.r, scol.g, scol.b, 0.14))
        v.draw_circle(spos, sr * 1.5, Color(scol.r, scol.g, scol.b, 0.25))
        v.draw_circle(spos, sr, scol)

        if smag < 1.4 or (smag < 2.7 and fov < 50.0) or fov < 22.0:
            _tel_text(v, font, spos + Vector2(sr + 6.0, -sr), str(star["name"]), name_size, Color(0.9, 0.95, 1.0, 0.95))

    # Nazwy gwiazdozbiorów

    for ci in range(sky_cons.size()):

        var cn: Dictionary = sky_cons[ci]
        var cv: Vector3 = cn["center"]
        var cc := cv.dot(f)

        if cc < 0.1:
            continue

        var cpos := Vector2(
            center.x - cv.dot(e) / cc * px_scale,
            center.y - cv.dot(n) / cc * px_scale
        )

        var label_radius := radius * 0.92

        if wide:
            label_radius = INF

        if not _tel_inside(cpos, center, label_radius, size, wide, -40.0):
            continue

        var name_color := Color(0.6, 0.82, 1.0, 0.95)

        if observed_cons.has(str(cn["id"])):
            name_color = Color(1.0, 0.86, 0.4, 1.0)

        var label_size := con_size

        if ci == telescope_current:
            label_size = int(con_size * 1.15)

        _tel_text(v, font, cpos + Vector2(-140.0, -6.0), str(cn["name"]), label_size, name_color, HORIZONTAL_ALIGNMENT_CENTER, 280.0)

    # Maska okularu (tylko w widoku z okularem)

    if not wide:

        var thick := center.length() - radius + 8.0

        v.draw_arc(center, radius + thick * 0.5, 0.0, TAU, 180, Color.BLACK, thick, true)
        v.draw_arc(center, radius, 0.0, TAU, 180, Color(0.45, 0.47, 0.52), 4.0, true)

    var arm := 16.0 * ui

    v.draw_line(center + Vector2(-arm, 0.0), center + Vector2(-5.0, 0.0), Color(1, 1, 1, 0.3), 1.0)
    v.draw_line(center + Vector2(5.0, 0.0), center + Vector2(arm, 0.0), Color(1, 1, 1, 0.3), 1.0)
    v.draw_line(center + Vector2(0.0, -arm), center + Vector2(0.0, -5.0), Color(1, 1, 1, 0.3), 1.0)
    v.draw_line(center + Vector2(0.0, 5.0), center + Vector2(0.0, arm), Color(1, 1, 1, 0.3), 1.0)


# ============================================================
# POMOC I USTAWIENIA (klawisz H): sterowanie, misje, cele
# ============================================================

func _load_settings() -> void:

    var cfg := ConfigFile.new()

    if cfg.load("user://settings.cfg") != OK:
        return

    mouse_scale = clampf(float(cfg.get_value("settings", "mouse_scale", 1.0)), 0.3, 2.5)
    hud_hints = bool(cfg.get_value("settings", "hud_hints", true))


func _save_settings() -> void:

    var cfg := ConfigFile.new()

    cfg.set_value("settings", "mouse_scale", mouse_scale)
    cfg.set_value("settings", "hud_hints", hud_hints)

    cfg.save("user://settings.cfg")


func _is_fullscreen() -> bool:

    var mode := DisplayServer.window_get_mode()

    return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _set_fullscreen(on: bool) -> void:

    if on:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
    else:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _toggle_fullscreen() -> void:

    _set_fullscreen(not _is_fullscreen())


func _help_allowed() -> bool:

    # Pomoc działa wszędzie poza oknami rozmów, sklepów i teleskopu

    return (
        state == State.IDLE or state == State.COUNTDOWN or state == State.LIFTOFF
        or state == State.FLYING or state == State.LANDING or state == State.SURFACE
        or state == State.RETURNING or state == State.WARP
    )


func _create_help_ui() -> void:

    help_layer = CanvasLayer.new()
    help_layer.name = "HelpInterface"
    help_layer.layer = 20
    help_layer.visible = false

    add_child(help_layer)

    var dim := ColorRect.new()

    dim.color = Color(0.0, 0.0, 0.02, 0.7)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP

    help_layer.add_child(dim)

    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    help_panel = PanelContainer.new()

    var style := StyleBoxFlat.new()

    style.bg_color = Color(0.04, 0.07, 0.13, 0.97)
    style.border_color = Color(0.3, 0.75, 1.0)
    style.set_border_width_all(2)
    style.set_corner_radius_all(12)
    style.set_content_margin_all(22)

    help_panel.add_theme_stylebox_override("panel", style)
    help_panel.custom_minimum_size = Vector2(980, 620)

    help_layer.add_child(help_panel)

    help_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
    help_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
    help_panel.grow_vertical = Control.GROW_DIRECTION_BOTH

    var vbox := VBoxContainer.new()

    vbox.add_theme_constant_override("separation", 10)

    help_panel.add_child(vbox)

    var title := Label.new()

    title.text = "USTAWIENIA I POMOC"
    title.add_theme_font_size_override("font_size", 28)
    title.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))

    vbox.add_child(title)

    help_status = Label.new()
    help_status.add_theme_font_size_override("font_size", 17)
    help_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))

    vbox.add_child(help_status)

    var tab_row := HBoxContainer.new()

    tab_row.add_theme_constant_override("separation", 8)

    vbox.add_child(tab_row)

    var tab_names := ["1  STEROWANIE", "2  MISJE", "3  CELE", "4  USTAWIENIA"]

    help_tabs.clear()

    for i in range(tab_names.size()):

        var button := Button.new()

        button.text = tab_names[i]
        button.toggle_mode = true
        button.focus_mode = Control.FOCUS_NONE
        button.custom_minimum_size = Vector2(210, 38)
        button.add_theme_font_size_override("font_size", 18)

        button.pressed.connect(_help_set_tab.bind(i))

        tab_row.add_child(button)
        help_tabs.append(button)

    help_text = RichTextLabel.new()

    help_text.bbcode_enabled = true
    help_text.scroll_active = true
    help_text.focus_mode = Control.FOCUS_NONE
    help_text.custom_minimum_size = Vector2(930, 430)
    help_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
    help_text.add_theme_font_size_override("normal_font_size", 19)
    help_text.add_theme_font_size_override("bold_font_size", 21)

    vbox.add_child(help_text)

    # Zakładka USTAWIENIA

    help_settings_box = VBoxContainer.new()

    help_settings_box.add_theme_constant_override("separation", 16)
    help_settings_box.custom_minimum_size = Vector2(930, 430)
    help_settings_box.visible = false

    vbox.add_child(help_settings_box)

    var note := Label.new()

    note.text = "Ustawienia zapisują się automatycznie i działają we wszystkich oknach zapisu."
    note.add_theme_font_size_override("font_size", 18)
    note.add_theme_color_override("font_color", Color(0.75, 0.82, 0.92))

    help_settings_box.add_child(note)

    help_hint_check = CheckButton.new()

    help_hint_check.text = "Pokazuj podpowiedź sterowania w locie (dół ekranu)"
    help_hint_check.focus_mode = Control.FOCUS_NONE
    help_hint_check.add_theme_font_size_override("font_size", 20)
    help_hint_check.toggled.connect(_on_hint_toggled)

    help_settings_box.add_child(help_hint_check)

    help_full_check = CheckButton.new()

    help_full_check.text = "Pełny ekran (F11)"
    help_full_check.focus_mode = Control.FOCUS_NONE
    help_full_check.add_theme_font_size_override("font_size", 20)
    help_full_check.toggled.connect(_set_fullscreen)

    help_settings_box.add_child(help_full_check)

    var full_note := Label.new()

    full_note.text = "Gra uruchomiona w zakładce Game edytora Godot nie przejdzie na pełny ekran. Wyłącz osadzanie gry (Embed Game on Next Play) albo uruchom wyeksportowaną grę."
    full_note.add_theme_font_size_override("font_size", 15)
    full_note.add_theme_color_override("font_color", Color(0.6, 0.68, 0.8))
    full_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    full_note.custom_minimum_size = Vector2(900, 0)

    help_settings_box.add_child(full_note)

    var sens_row := HBoxContainer.new()

    sens_row.add_theme_constant_override("separation", 14)

    help_settings_box.add_child(sens_row)

    var sens_title := Label.new()

    sens_title.text = "Czułość myszy"
    sens_title.add_theme_font_size_override("font_size", 20)

    sens_row.add_child(sens_title)

    help_sens_slider = HSlider.new()

    help_sens_slider.min_value = 0.3
    help_sens_slider.max_value = 2.5
    help_sens_slider.step = 0.05
    help_sens_slider.value = 1.0
    help_sens_slider.focus_mode = Control.FOCUS_NONE
    help_sens_slider.custom_minimum_size = Vector2(360, 28)
    help_sens_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    help_sens_slider.value_changed.connect(_on_sens_changed)

    sens_row.add_child(help_sens_slider)

    help_sens_label = Label.new()

    help_sens_label.add_theme_font_size_override("font_size", 20)
    help_sens_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))

    sens_row.add_child(help_sens_label)

    var footer := Label.new()

    footer.text = "H lub ESC - zamknij   |   1-4 - zakładki   |   F10 - menu gry i zapis"
    footer.add_theme_font_size_override("font_size", 16)
    footer.add_theme_color_override("font_color", Color(0.6, 0.68, 0.8))

    vbox.add_child(footer)


func _open_help() -> void:

    help_open = true
    help_prev_captured = mouse_captured

    mouse_captured = false
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

    help_hint_check.set_pressed_no_signal(hud_hints)
    help_full_check.set_pressed_no_signal(_is_fullscreen())
    help_sens_slider.set_value_no_signal(mouse_scale)
    help_sens_label.text = "%.2fx" % mouse_scale

    help_layer.visible = true

    _help_refresh()


func _close_help() -> void:

    help_open = false

    help_layer.visible = false

    if help_prev_captured:
        mouse_captured = true
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    _save_settings()


func _help_set_tab(index: int) -> void:

    help_tab = index

    _help_refresh()


func _on_hint_toggled(pressed: bool) -> void:

    hud_hints = pressed

    if not pressed and controls_label != null:
        controls_label.visible = false


func _on_sens_changed(value: float) -> void:

    mouse_scale = value

    help_sens_label.text = "%.2fx" % value


func _help_refresh() -> void:

    for i in range(help_tabs.size()):
        help_tabs[i].set_pressed_no_signal(i == help_tab)

    help_settings_box.visible = help_tab == 3
    help_text.visible = help_tab != 3

    var ship_name := str(ships[equipped]["id"])

    help_status.text = "KULE: %d/%d   |   STOJAK: %d/%d   |   $%d   |   STATEK: %s" % [
        _count_main("collected"), main_total, _count_main("placed"), main_total, money, ship_name
    ]

    if help_tab == 0:
        help_text.text = _help_controls_bb()
    elif help_tab == 1:
        help_text.text = _help_missions_bb()
    elif help_tab == 2:
        help_text.text = _help_goals_bb()


func _help_key(keys: String, description: String) -> String:

    return "[color=#ffd966]%s[/color]  -  %s\n" % [keys, description]


func _help_title(text: String) -> String:

    return "\n[b][color=#66ccff]%s[/color][/b]\n" % text


func _help_controls_bb() -> String:

    var text := "[b][color=#66ccff]NA PIESZO (baza i powierzchnie planet)[/color][/b]\n"

    text += _help_key("W A S D", "ruch")
    text += _help_key("MYSZ", "kamera")
    text += _help_key("SHIFT", "bieg")
    text += _help_key("SPACJA", "skok")
    text += _help_key("E", "rozmowa, rakieta, stocznia, warsztat, teleskop, stojak; na planecie: odlot z rakiety")
    text += _help_key("LPM", "kilof (na powierzchni planety)")

    text += _help_title("W LOCIE (rakieta i UFO)")

    text += _help_key("MYSZ", "kierunek lotu")
    text += _help_key("W / S", "ciąg silnika")
    text += _help_key("X", "stop")
    text += _help_key("A / D", "boki")
    text += _help_key("SPACJA / CTRL", "góra / dół")
    text += _help_key("Q / E", "przechył")
    text += _help_key("SHIFT", "hiper-napęd")
    text += _help_key("TAB", "następny cel")
    text += _help_key("L", "lądowanie (nisko nad planetą)")
    text += _help_key("B", "powrót do bazy")
    text += _help_key("LPM / F", "blaster (w Mgławicy Oriona)")

    text += _help_title("TELESKOP")

    text += _help_key("MYSZ", "obracanie nieba")
    text += _help_key("KÓŁKO / STRZAŁKI GÓRA-DÓŁ", "przybliżenie")
    text += _help_key("STRZAŁKI LEWO-PRAWO / TAB", "następny gwiazdozbiór")
    text += _help_key("V", "przełącz widok: okular lub szeroki ekran")
    text += _help_key("Q / E", "wyjście")

    text += _help_title("ROZMOWY, STOCZNIA I WARSZTAT")

    text += _help_key("E", "dalej w rozmowie")
    text += _help_key("Q", "wyjście z rozmowy")
    text += _help_key("1 - 4", "wybór statku lub ulepszenia")

    text += _help_title("OGÓLNE")

    text += _help_key("H", "to okno (sterowanie, misje, cele, ustawienia)")
    text += _help_key("ESC", "zwolnij lub przechwyć mysz")
    text += _help_key("F11", "pełny ekran (w osobnym oknie gry)")
    text += _help_key("F10", "menu gry i zapis")

    return text


func _help_line(done: bool, title: String, progress: String, note: String = "") -> String:

    var mark := "[color=#8a8f99][lb] [rb][/color]"
    var title_color := "#e8eef7"

    if done:
        mark = "[color=#66ff88][lb]x[rb][/color]"
        title_color = "#9be8b0"

    var line := "%s [color=%s]%s[/color]" % [mark, title_color, title]

    if progress != "":
        line += "   [color=#ffd966]%s[/color]" % progress

    if note != "":
        line += "\n        [color=#9aa7b8]%s[/color]" % note

    return line + "\n"


func _help_missions_bb() -> String:

    var collected := _count_main("collected")
    var placed := _count_main("placed")
    var planet_x_done := bool(bodies[int(body_index["planet_x"])]["collected"])

    var total_upgrades := 0

    for u in upgrades:
        total_upgrades += int(u)

    var text := "[b][color=#66ccff]MISJE[/color][/b]\n\n"

    text += _help_line(
        collected >= main_total, "Zbierz kule wszystkich planet i księżyców",
        "%d/%d" % [collected, main_total],
        "Podlatuj do kul albo wykopuj je kilofem na powierzchni (pomaga detektor)."
    )

    text += _help_line(
        placed >= main_total, "Postaw wszystkie kule na stojaku",
        "%d/%d" % [placed, main_total],
        "Wróć do bazy (B) i naciśnij E przy stojaku. Nagroda: przepustka VIP."
    )

    text += _help_line(
        vip and planet_x_done, "Przepustka VIP i kula Planety X",
        "VIP: %s" % ("tak" if vip else "nie"),
        "Po zdobyciu VIP daleko za Plutonem pojawia się Planeta X."
    )

    text += _help_line(
        orion_unlocked, "Pokonaj Cyklopa w Mgławicy Oriona", "",
        "Teleport nad bazą. Celuj w oko, a naprowadzane pociski zestrzeliwuj blasterem."
    )

    text += _help_line(
        orion_claimed.size() >= ORION_STAR_COUNT, "Skompletuj gwiazdozbiór Oriona",
        "%d/%d" % [orion_claimed.size(), ORION_STAR_COUNT],
        "Odblokowuje się po pokonaniu Cyklopa. Pokonaj strażnika każdej gwiazdy i wleć w nią."
    )

    text += _help_line(
        blaster_level >= 1, "Odnajdź kapitana Tymona na Makemake", "",
        "Makemake krąży za Plutonem. Kapitan da Ci blaster Mk II."
    )

    text += _help_line(
        int(upgrades[equipped]) >= MAX_UPGRADES, "Ulepsz statek u mechanika Wojtka",
        "%d/%d (wszystkie statki: %d)" % [int(upgrades[equipped]), MAX_UPGRADES, total_upgrades],
        "Każde ulepszenie to +50 do prędkości."
    )

    text += _help_line(
        observed_cons.size() >= SKY_CONSTELLATION_COUNT, "Zaobserwuj gwiazdozbiory przez teleskop",
        "%d/%d" % [observed_cons.size(), SKY_CONSTELLATION_COUNT],
        "Teleskop stoi w bazie. Ustaw gwiazdozbiór w środku pola widzenia."
    )

    return text


func _help_goals_bb() -> String:

    var collected := _count_main("collected")
    var placed := _count_main("placed")
    var carried := collected - placed

    var hints := []

    if carried > 0:
        hints.append("Masz %d kul do postawienia: wróć do bazy (B) i naciśnij E przy stojaku." % carried)

    if collected < main_total:
        hints.append("Poleć po kolejną kulę: TAB wybiera cel, a znacznik pokazuje kierunek i odległość.")

    if not orion_unlocked:
        hints.append("Pokonaj Cyklopa w Mgławicy Oriona (teleport nad bazą).")
    elif orion_claimed.size() < ORION_STAR_COUNT:
        hints.append("Zbierz pozostałe %d gwiazd Oriona: pokonaj strażników i wleć w gwiazdy." % (ORION_STAR_COUNT - orion_claimed.size()))

    if blaster_level < 1:
        hints.append("Znajdź kapitana Tymona na Makemake (za Plutonem), żeby dostać blaster Mk II.")

    if int(upgrades[equipped]) < MAX_UPGRADES:
        hints.append("Ulepsz statek u Wojtka: następne ulepszenie kosztuje $%d (masz $%d)." % [_upgrade_cost(int(upgrades[equipped])), money])

    if observed_cons.size() < SKY_CONSTELLATION_COUNT:
        hints.append("Zaobserwuj kolejne gwiazdozbiory w teleskopie (%d/%d)." % [observed_cons.size(), SKY_CONSTELLATION_COUNT])

    var text := "[b][color=#66ccff]CELE NA TERAZ[/color][/b]\n\n"

    if hints.is_empty():
        text += "[color=#9be8b0]Wszystko zrobione. Możesz już tylko podziwiać kosmos.[/color]\n"

    var shown := 0

    for hint in hints:

        if shown >= 5:
            break

        text += "[color=#ffd966]>[/color] %s\n\n" % hint
        shown += 1

    text += "\n[b][color=#66ccff]CELE DŁUGOTERMINOWE[/color][/b]\n\n"

    text += _help_line(placed >= main_total, "Wszystkie kule na stojaku", "%d/%d" % [placed, main_total])
    text += _help_line(orion_claimed.size() >= ORION_STAR_COUNT, "Cały gwiazdozbiór Oriona", "%d/%d" % [orion_claimed.size(), ORION_STAR_COUNT])
    text += _help_line(blaster_level >= 1, "Blaster Mk II", "")

    var maxed := 0

    for u in upgrades:

        if int(u) >= MAX_UPGRADES:
            maxed += 1

    text += _help_line(maxed >= ships.size(), "Maksymalne ulepszenia wszystkich statków", "%d/%d" % [maxed, ships.size()])
    text += _help_line(observed_cons.size() >= SKY_CONSTELLATION_COUNT, "Wszystkie gwiazdozbiory zaobserwowane", "%d/%d" % [observed_cons.size(), SKY_CONSTELLATION_COUNT])

    return text


# ============================================================
# KULE I ODŁAMKI LEŻĄ NA POWIERZCHNI CIAŁ
# ============================================================

func _surface_node(parent: Node3D, dir: Vector3, distance: float) -> Node3D:

    var node := Node3D.new()

    parent.add_child(node)

    node.position = dir * distance

    # Lokalna oś Y wskazuje "w górę" od powierzchni

    if dir.dot(Vector3.UP) < -0.999:
        node.basis = Basis(Vector3.RIGHT, PI)
    else:
        node.basis = Basis(Quaternion(Vector3.UP, dir))

    return node


func _shard_color(value: int) -> Color:

    if value < 20:
        return Color(0.3, 0.9, 1.0)

    if value < 45:
        return Color(0.4, 1.0, 0.5)

    if value < 75:
        return Color(0.75, 0.45, 1.0)

    return Color(1.0, 0.85, 0.3)


func _shard_material(color: Color) -> StandardMaterial3D:

    var key := color.to_html()

    if shard_mats.has(key):
        return shard_mats[key]

    var mat := StandardMaterial3D.new()

    mat.albedo_color = color
    mat.emission_enabled = true
    mat.emission = color
    mat.emission_energy_multiplier = 2.5
    mat.roughness = 0.2

    shard_mats[key] = mat

    return mat


func _build_orb(b: Dictionary, spinner: Node3D, r: float) -> void:

    var dir: Vector3 = b["orb_dir"]

    var orb := _surface_node(spinner, dir.normalized(), r + ORB_HOVER)
    orb.name = "Orb_" + str(b["id"])

    var core_mat := StandardMaterial3D.new()

    core_mat.albedo_color = Color(1.0, 0.85, 0.3)
    core_mat.emission_enabled = true
    core_mat.emission = Color(1.0, 0.8, 0.25)
    core_mat.emission_energy_multiplier = 3.5

    var core_mesh := SphereMesh.new()

    core_mesh.radius = 14.0
    core_mesh.height = 28.0
    core_mesh.radial_segments = 24
    core_mesh.rings = 12

    _add_mesh(orb, core_mesh, core_mat, Vector3.ZERO)

    _add_atmosphere(orb, 42.0, Color(1.0, 0.75, 0.2), 1.4, 2.2, false, orb)

    # Pionowa wiązka światła ułatwia znalezienie kuli na powierzchni

    var beam_mat := StandardMaterial3D.new()

    beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    beam_mat.albedo_color = Color(1.0, 0.8, 0.25, 0.28)

    var beam_mesh := CylinderMesh.new()

    beam_mesh.top_radius = 1.5
    beam_mesh.bottom_radius = 5.0
    beam_mesh.height = 700.0
    beam_mesh.radial_segments = 12

    var beam := _add_mesh(orb, beam_mesh, beam_mat, Vector3(0, 350, 0))
    beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    b["orb"] = orb


func _build_shards(b: Dictionary, spinner: Node3D, r: float) -> void:

    var rng := RandomNumberGenerator.new()
    rng.seed = str(b["id"]).hash()

    var count := clampi(int(r / 250.0) + 4, 4, 12)
    var value: int = b["shard_value"]

    var color := _shard_color(value)
    var mat := _shard_material(color)

    var crystal_mesh := SphereMesh.new()

    crystal_mesh.radius = 3.0
    crystal_mesh.height = 9.0
    crystal_mesh.radial_segments = 4
    crystal_mesh.rings = 2

    var shards: Array = []

    for k in range(count):

        var dir := Vector3.UP

        if b["id"] == "earth" and k < 3:

            # Kilka odłamków tuż obok bazy (łatwy start)

            dir = Vector3(
                rng.randf_range(-0.1, 0.1),
                1.0,
                rng.randf_range(-0.1, 0.1)
            ).normalized()

        else:

            var z := rng.randf_range(-1.0, 1.0)
            var a := rng.randf_range(0.0, TAU)
            var ring := sqrt(1.0 - z * z)

            dir = Vector3(ring * cos(a), z, ring * sin(a))

        var node := _surface_node(spinner, dir, r + 4.5)

        _add_mesh(node, crystal_mesh, mat, Vector3.ZERO)
        _add_atmosphere(node, 22.0, color, 1.3, 1.6, false, node)

        shards.append({"node": node, "value": value, "alive": true})

    b["shards"] = shards


func _shards_alive(b: Dictionary) -> int:

    var shards: Array = b["shards"]
    var alive := 0

    for k in range(shards.size()):

        var s: Dictionary = shards[k]

        if s["alive"]:
            alive += 1

    return alive


func _check_pickups(center: Vector3, shard_radius: float, orb_radius: float) -> void:

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]

        if b["landable"]:
            continue

        var body_center: Vector3 = b["pos"]

        # Sprawdzamy tylko ciała, przy których powierzchni jesteśmy

        if center.distance_to(body_center) - float(b["r"]) > PICKUP_SCAN_ALTITUDE:
            continue

        if not b["collected"]:

            var orb_pos: Vector3 = b["orb_pos"]

            if center.distance_to(orb_pos) < orb_radius:
                _collect_body(i)

        var shards: Array = b["shards"]

        for k in range(shards.size()):

            var s: Dictionary = shards[k]

            if not s["alive"]:
                continue

            var node: Node3D = s["node"]

            if center.distance_to(node.global_position) < shard_radius:
                _collect_shard(b, s)


func _collect_shard(b: Dictionary, s: Dictionary) -> void:

    s["alive"] = false

    var node: Node3D = s["node"]
    node.visible = false

    var value: int = s["value"]

    money += value

    _gain("+$%d   ODŁAMEK (%s)" % [value, b["name"]])

    _update_counters()
    _save_progress()


func _respawn_shards() -> void:

    for b in bodies:

        var shards: Array = b["shards"]

        for k in range(shards.size()):

            var s: Dictionary = shards[k]
            var node: Node3D = s["node"]

            s["alive"] = true
            node.visible = true

        # Odłamki i złoża na powierzchniach też się odnawiają

        if b.has("surface"):

            var data: Dictionary = b["surface"]

            var surface_shard_list: Array = data["shards"]

            for k in range(surface_shard_list.size()):

                var ss: Dictionary = surface_shard_list[k]
                ss["alive"] = true

            var deposit_list: Array = data["deposits"]

            for k in range(deposit_list.size()):

                var dd: Dictionary = deposit_list[k]
                dd["alive"] = true


func _gain(text: String) -> void:

    gain_label.text = text
    gain_label.visible = true
    gain_label.modulate.a = 1.0

    gain_time = 1.6


# ============================================================
# LĄDOWANIE NA PLANETACH I KSIĘŻYCACH, KILOF, DETEKTOR KULI
# ============================================================

func _create_pickaxe() -> void:

    pickaxe = Node3D.new()
    pickaxe.name = "Kilof"
    pickaxe.position = Vector3(0, -0.87, 0)
    pickaxe.visible = false

    arms[1].add_child(pickaxe)

    var handle_mat := _material(Color(0.35, 0.22, 0.1))
    var head_mat := _material(Color(0.55, 0.58, 0.62))
    head_mat.metallic = 0.9
    head_mat.roughness = 0.35

    var handle_mesh := CylinderMesh.new()

    handle_mesh.top_radius = 0.03
    handle_mesh.bottom_radius = 0.03
    handle_mesh.height = 1.1
    handle_mesh.radial_segments = 8

    _add_mesh(pickaxe, handle_mesh, handle_mat, Vector3(0, -0.05, -0.5), Vector3(90, 0, 0))

    _box(pickaxe, Vector3(0.62, 0.08, 0.09), head_mat, Vector3(0, -0.05, -1.02))
    _box(pickaxe, Vector3(0.1, 0.08, 0.2), head_mat, Vector3(0.34, -0.05, -1.02))
    _box(pickaxe, Vector3(0.1, 0.08, 0.2), head_mat, Vector3(-0.34, -0.05, -1.02))


func _ensure_surface_world() -> void:

    if surface_root != null:
        return

    surface_root = Node3D.new()
    surface_root.name = "SurfaceWorld"
    surface_root.position = SURFACE_CENTER
    surface_root.visible = false

    add_child(surface_root)

    var plane := PlaneMesh.new()
    plane.size = Vector2(30000.0, 30000.0)

    surface_material = ShaderMaterial.new()
    surface_material.shader = surface_shader

    var terrain := MeshInstance3D.new()

    terrain.mesh = plane
    terrain.material_override = surface_material

    surface_root.add_child(terrain)

    # Nieskończona płaszczyzna kolizji

    var body := StaticBody3D.new()
    surface_root.add_child(body)

    var collision := CollisionShape3D.new()
    collision.shape = WorldBoundaryShape3D.new()

    body.add_child(collision)

    surface_items = Node3D.new()
    surface_items.name = "Items"

    surface_root.add_child(surface_items)


func _random_surface_pos(rng: RandomNumberGenerator, r_min: float, r_max: float) -> Vector3:

    var angle := rng.randf_range(0.0, TAU)
    var dist := sqrt(rng.randf_range(r_min * r_min, r_max * r_max))

    return Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)


func _make_surface_data(b: Dictionary) -> void:

    # Układ powierzchni jest losowy i pamiętany do końca sesji.
    # Obszar jest zmniejszony przez SURFACE_SCALE (krótsze wyprawy po kulę).

    var rng := RandomNumberGenerator.new()
    rng.randomize()

    var count := clampi(int(float(b["r"]) / 160.0) + 6, 6, 14)

    var shards: Array = []

    for k in range(count):

        shards.append({
            "pos": _random_surface_pos(rng, 40.0 * SURFACE_SCALE, 900.0 * SURFACE_SCALE),
            "alive": true
        })

    var deposits: Array = []

    for k in range(3):

        deposits.append({
            "pos": _random_surface_pos(rng, 60.0 * SURFACE_SCALE, 1000.0 * SURFACE_SCALE),
            "alive": true
        })

    b["surface"] = {
        "shards": shards,
        "deposits": deposits,
        "orb_pos": _random_surface_pos(rng, 300.0 * SURFACE_SCALE, 1100.0 * SURFACE_SCALE),
        "seed": rng.randi()
    }


func _build_scatter(seed_value: int, colors: Array) -> void:

    var rng := RandomNumberGenerator.new()
    rng.seed = seed_value

    var rock_color: Color = colors[mini(1, colors.size() - 1)]
    rock_color = rock_color.darkened(0.35)

    var rock_mat := StandardMaterial3D.new()

    rock_mat.albedo_color = rock_color
    rock_mat.roughness = 0.95
    rock_mat.metallic = 0.0

    # Głazy

    var rock_mesh := SphereMesh.new()

    rock_mesh.radius = 1.0
    rock_mesh.height = 2.0
    rock_mesh.radial_segments = 8
    rock_mesh.rings = 5
    rock_mesh.material = rock_mat

    var rock_count := 300

    var rocks := MultiMesh.new()

    rocks.transform_format = MultiMesh.TRANSFORM_3D
    rocks.mesh = rock_mesh
    rocks.instance_count = rock_count

    for i in range(rock_count):

        var angle := rng.randf_range(0.0, TAU)
        var dist := 15.0 + 2400.0 * SURFACE_SCALE * pow(rng.randf(), 0.6)

        var sx := rng.randf_range(0.5, 3.5)
        var sy := sx * rng.randf_range(0.4, 0.9)
        var sz := sx * rng.randf_range(0.7, 1.3)

        var rock_basis := (
            Basis(Vector3.UP, rng.randf_range(0.0, TAU))
            * Basis.from_scale(Vector3(sx, sy, sz))
        )

        rocks.set_instance_transform(
            i,
            Transform3D(rock_basis, Vector3(cos(angle) * dist, sy * 0.35, sin(angle) * dist))
        )

    var rock_instance := MultiMeshInstance3D.new()

    rock_instance.multimesh = rocks
    rock_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    surface_items.add_child(rock_instance)

    # Góry na horyzoncie

    var mountain_mat := StandardMaterial3D.new()

    mountain_mat.albedo_color = rock_color.lightened(0.1)
    mountain_mat.roughness = 1.0
    mountain_mat.metallic = 0.0

    var mountain_mesh := CylinderMesh.new()

    mountain_mesh.top_radius = 0.0
    mountain_mesh.bottom_radius = 1.0
    mountain_mesh.height = 1.0
    mountain_mesh.radial_segments = 7
    mountain_mesh.material = mountain_mat

    var mountain_count := 28

    var mountains := MultiMesh.new()

    mountains.transform_format = MultiMesh.TRANSFORM_3D
    mountains.mesh = mountain_mesh
    mountains.instance_count = mountain_count

    for i in range(mountain_count):

        var angle := (TAU * float(i) / float(mountain_count)) + rng.randf_range(-0.1, 0.1)
        var dist := rng.randf_range(6000.0, 12000.0) * SURFACE_SCALE

        var width := rng.randf_range(600.0, 1800.0) * 0.7
        var height := rng.randf_range(200.0, 900.0) * 0.7

        var mountain_basis := (
            Basis(Vector3.UP, rng.randf_range(0.0, TAU))
            * Basis.from_scale(Vector3(width, height, width))
        )

        mountains.set_instance_transform(
            i,
            Transform3D(mountain_basis, Vector3(cos(angle) * dist, height * 0.5, sin(angle) * dist))
        )

    var mountain_instance := MultiMeshInstance3D.new()

    mountain_instance.multimesh = mountains
    mountain_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    surface_items.add_child(mountain_instance)


func _build_surface_items(b: Dictionary) -> void:

    for child in surface_items.get_children():
        child.queue_free()

    surface_diggables.clear()
    surface_shards.clear()

    surface_root.visible = true

    var data: Dictionary = b["surface"]
    var colors: Array = b["colors"]
    var airy := b.has("atmo")
    var last := colors.size() - 1

    surface_material.set_shader_parameter("c0", colors[0])
    surface_material.set_shader_parameter("c1", colors[mini(1, last)])
    surface_material.set_shader_parameter("c2", colors[mini(2, last)])
    surface_material.set_shader_parameter("c3", colors[mini(3, last)])
    surface_material.set_shader_parameter(
        "craters",
        clampf(float(b["craters"]) * (0.5 if airy else 1.0), 0.0, 1.6)
    )
    surface_material.set_shader_parameter("seed", float(str(b["id"]).hash() % 1000))

    _build_scatter(int(data["seed"]), colors)

    var shard_color := _shard_color(int(b["shard_value"]))
    var shard_mat := _shard_material(shard_color)
    var gold_mat := _shard_material(Color(1.0, 0.85, 0.3))

    var crystal_mesh := SphereMesh.new()

    crystal_mesh.radius = 0.7
    crystal_mesh.height = 2.4
    crystal_mesh.radial_segments = 4
    crystal_mesh.rings = 2

    # Odłamki leżące na ziemi

    var shard_data: Array = data["shards"]

    for k in range(shard_data.size()):

        var s: Dictionary = shard_data[k]

        if not s["alive"]:
            continue

        var spos: Vector3 = s["pos"]

        var node := Node3D.new()

        surface_items.add_child(node)
        node.position = spos + Vector3(0, 0.9, 0)

        _add_mesh(node, crystal_mesh, shard_mat, Vector3.ZERO)
        _add_atmosphere(node, 5.0, shard_color, 1.3, 1.6, false, node)

        surface_shards.append({"node": node, "data": s})

    # Złoża do wykopania kilofem (3 uderzenia)

    var rock_color: Color = colors[mini(1, last)]

    var deposit_mat := StandardMaterial3D.new()

    deposit_mat.albedo_color = rock_color.darkened(0.45)
    deposit_mat.roughness = 0.95

    var big_rock_mesh := SphereMesh.new()

    big_rock_mesh.radius = 1.0
    big_rock_mesh.height = 2.0
    big_rock_mesh.radial_segments = 10
    big_rock_mesh.rings = 6

    var deposit_data: Array = data["deposits"]

    for k in range(deposit_data.size()):

        var dd: Dictionary = deposit_data[k]

        if not dd["alive"]:
            continue

        var dpos: Vector3 = dd["pos"]

        var node := Node3D.new()

        surface_items.add_child(node)
        node.position = dpos

        _add_mesh(node, big_rock_mesh, deposit_mat, Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(2.4, 1.8, 2.4))

        for c in range(4):

            var ca := TAU * float(c) / 4.0 + 0.4

            _add_mesh(
                node,
                crystal_mesh,
                gold_mat,
                Vector3(cos(ca) * 1.5, 1.7, sin(ca) * 1.5),
                Vector3(sin(ca) * 25.0, 0.0, -cos(ca) * 25.0),
                Vector3(1.2, 1.2, 1.2)
            )

        surface_diggables.append({"node": node, "kind": "deposit", "ref": dd, "needed": 3, "hits": 0})

    # Zakopana kula (kopiec ziemi)

    if not b["collected"]:

        var mound_color: Color = colors[0]

        var mound_mat := StandardMaterial3D.new()

        mound_mat.albedo_color = mound_color.darkened(0.25)
        mound_mat.roughness = 1.0
        mound_mat.emission_enabled = true
        mound_mat.emission = Color(1.0, 0.7, 0.2)
        mound_mat.emission_energy_multiplier = 0.15

        var stone_mat := StandardMaterial3D.new()

        stone_mat.albedo_color = rock_color.darkened(0.2)
        stone_mat.roughness = 1.0

        var mpos: Vector3 = data["orb_pos"]

        var mound := Node3D.new()

        surface_items.add_child(mound)
        mound.position = mpos

        _add_mesh(mound, big_rock_mesh, mound_mat, Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(2.6, 1.0, 2.6))

        for c in range(6):

            var sa := TAU * float(c) / 6.0

            _add_mesh(
                mound,
                big_rock_mesh,
                stone_mat,
                Vector3(cos(sa) * 2.6, 0.2, sin(sa) * 2.6),
                Vector3.ZERO,
                Vector3(0.4, 0.3, 0.4)
            )

        surface_diggables.append({"node": mound, "kind": "mound", "ref": data, "needed": 5, "hits": 0})


func _apply_surface_environment(b: Dictionary) -> void:

    var airy := b.has("atmo")
    var colors: Array = b["colors"]

    var top := Color(0.003, 0.005, 0.015)
    var horizon := Color(0.01, 0.012, 0.03)
    var star_level := 1.0
    var ambient := 0.18

    if airy:

        var atmo: Color = b["atmo"]

        top = atmo.darkened(0.55)
        horizon = atmo.lerp(Color(1, 1, 1), 0.25)
        star_level = 0.0
        ambient = 0.55

    var ground_color: Color = colors[mini(1, colors.size() - 1)]

    sky_material.sky_top_color = top
    sky_material.sky_horizon_color = horizon
    sky_material.ground_horizon_color = horizon.lerp(ground_color, 0.5)
    sky_material.ground_bottom_color = ground_color.darkened(0.5)

    environment.ambient_light_color = horizon.lerp(Color(1, 1, 1), 0.35)
    environment.ambient_light_energy = ambient

    environment.fog_enabled = true
    environment.fog_light_color = horizon if airy else Color(0.02, 0.02, 0.03)
    environment.fog_density = 0.0004 if airy else 0.0001
    environment.fog_sky_affect = 0.0

    var body_pos: Vector3 = b["pos"]
    var sun_distance := body_pos.distance_to(sun_position)

    sunlight.light_energy = clampf(2.4 - sun_distance / 150000.0, 0.8, 2.4)
    sunlight.global_basis = Basis.looking_at(
        Vector3(-0.5, -0.65, -0.55).normalized(),
        Vector3.UP
    )

    star_material.albedo_color = Color(star_level, star_level, star_level)


func _cleanup_surface() -> void:

    on_surface = false
    surface_gravity = 1.0

    if surface_root != null:
        surface_root.visible = false

    for other in bodies:

        var root: Node3D = other["root"]
        root.visible = _body_active(other)

    environment.fog_enabled = false
    environment.ambient_light_color = Color(0.4, 0.45, 0.6)
    sunlight.light_energy = 2.0

    pickaxe.visible = false
    arms[1].rotation.x = 0.0

    swing_active = false

    _set_tymon_active(false)

    surface_diggables.clear()
    surface_shards.clear()


func _try_land() -> void:

    if nearest_index < 0 or nearest_surface > LAND_ALTITUDE:

        _toast(
            "Zleć niżej (poniżej %d m nad powierzchnią), żeby wylądować." % int(LAND_ALTITUDE),
            3.0
        )
        return

    var b: Dictionary = bodies[nearest_index]

    if not b["landable"]:

        var id: String = b["id"]

        if id == "sun":
            _toast("Słońce jest zbyt gorące do lądowania. Kulę i odłamki zbierzesz w locie, nisko nad powierzchnią.", 5.0)
        elif id == "earth":
            _toast("Na Ziemię wracasz klawiszem B.", 3.0)
        else:
            _toast("%s nie ma twardej powierzchni. Kulę i odłamki zbierzesz w locie, nisko nad chmurami." % b["name"], 5.0)

        return

    _begin_landing(nearest_index)


func _begin_landing(i: int) -> void:

    var b: Dictionary = bodies[i]

    if not b.has("surface"):
        _make_surface_data(b)

    landing_index = i
    landing_mode = 0
    landing_phase = 0
    landing_timer = 0.0

    state = State.LANDING

    var body_center: Vector3 = b["pos"]

    landing_dir = (_ship_center() - body_center).normalized()
    landing_start = rocket.global_position
    landing_distance = maxf(nearest_surface - 25.0, 10.0)
    landing_airy = b.has("atmo")

    # Dziób rakiety celuje w planetę

    var up_hint := Vector3.UP

    if absf(landing_dir.y) > 0.99:
        up_hint = Vector3.RIGHT

    flight_basis = Basis.looking_at(-landing_dir, up_hint)

    if landing_airy:
        fade_tint = Color(1.0, 0.45, 0.1)
    else:
        fade_tint = Color(0.0, 0.0, 0.0)

    ship_velocity = Vector3.ZERO

    marker_label.visible = false
    controls_label.visible = false
    land_label.visible = false

    status_label.text = "LĄDOWANIE: " + str(b["name"])
    info_label.text = ""

    if landing_airy:
        _toast("Wchodzisz w atmosferę: %s!" % b["name"], 4.0)
    else:
        _toast("Podchodzisz do lądowania: %s." % b["name"], 4.0)


func _update_landing(delta: float) -> void:

    landing_timer += delta

    if landing_mode == 0:

        if landing_phase == 0:

            # Opadanie w atmosferze: ognista poświata i drżenie kamery

            var t := clampf(landing_timer / 3.2, 0.0, 1.0)

            _update_nearest()

            rocket.basis = flight_basis * Basis(Vector3.RIGHT, -PI / 2.0)
            rocket.global_position = landing_start - landing_dir * landing_distance * t * t

            _set_engine(1.0)
            _update_ship_camera(delta)

            ship_camera.h_offset = randf_range(-1.0, 1.0) * 0.15 * t
            ship_camera.v_offset = randf_range(-1.0, 1.0) * 0.15 * t

            if landing_airy:
                fade_alpha = 0.75 * t
            else:
                fade_alpha = 0.0

            if t >= 1.0:

                landing_phase = 1
                landing_timer = 0.0
                landing_glow = fade_alpha

        elif landing_phase == 1:

            fade_alpha = lerpf(landing_glow, 1.0, clampf(landing_timer / 0.6, 0.0, 1.0))

            if landing_timer >= 0.6:

                _enter_surface()

                landing_phase = 2
                landing_timer = 0.0

        else:

            _update_camera_now()

            fade_alpha = 1.0 - clampf(landing_timer / 1.0, 0.0, 1.0)

            if landing_timer >= 1.0:

                fade_alpha = 0.0
                fade_tint = Color(0.0, 0.0, 0.0)
                state = State.SURFACE

    else:

        if landing_phase == 0:

            fade_alpha = clampf(landing_timer / 0.7, 0.0, 1.0)

            if landing_timer >= 0.7:

                _exit_surface_to_space()

                landing_phase = 1
                landing_timer = 0.0

        else:

            fade_alpha = 1.0 - clampf(landing_timer / 0.9, 0.0, 1.0)

            _update_ship_camera(delta)

            if landing_timer >= 0.9:

                fade_alpha = 0.0
                state = State.FLYING


func _enter_surface() -> void:

    var b: Dictionary = bodies[landing_index]

    _ensure_surface_world()
    _build_surface_items(b)

    on_surface = true
    surface_gravity = float(b["g"])

    # Ciała niebieskie znikają, zostaje tylko powierzchnia

    for other in bodies:

        var root: Node3D = other["root"]
        root.visible = false

    _set_engine(0.0)

    rocket.basis = Basis.IDENTITY
    rocket.global_position = SURFACE_CENTER

    ship_velocity = Vector3.ZERO
    throttle = 0.0

    ship_camera.h_offset = 0.0
    ship_camera.v_offset = 0.0

    player.global_position = SURFACE_CENTER + Vector3(7, 1.0, 5)
    player.velocity = Vector3.ZERO
    player.rotation = Vector3.ZERO
    player.visible = true

    pickaxe.visible = true
    swing_active = false

    camera_pivot.rotation = Vector3.ZERO
    camera.position = Vector3(0, 2.0, 7.0)
    camera.rotation = Vector3(camera_pitch, 0.0, 0.0)
    camera.current = true

    crosshair.visible = true

    _apply_surface_environment(b)
    _update_camera_now()

    var landed_text := "Wylądowałeś: %s. Znajdź kulę detektorem i wykop ją kilofem (LPM). Odłamki zbierasz, podchodząc do nich." % b["name"]

    _set_tymon_active(str(b["id"]) == "makemake")

    if str(b["id"]) == "makemake":
        landed_text += "\nObok rakiety stoi rozbity obóz kapitana Tymona. Podejdź do niego i naciśnij E."

    _toast(landed_text, 10.0)


func _try_leave_surface() -> void:

    var p := player.global_position
    var r := rocket.global_position

    if Vector2(p.x - r.x, p.z - r.z).length() > 10.0:
        _toast("Wróć do rakiety, żeby odlecieć.", 3.0)
        return

    state = State.LANDING
    landing_mode = 1
    landing_phase = 0
    landing_timer = 0.0

    fade_tint = Color(0.0, 0.0, 0.0)


func _exit_surface_to_space() -> void:

    var b: Dictionary = bodies[landing_index]

    _cleanup_surface()

    var body_center: Vector3 = b["pos"]
    var spawn_center := body_center + landing_dir * (float(b["r"]) + 140.0)

    var up_hint := Vector3.UP

    if absf(landing_dir.y) > 0.99:
        up_hint = Vector3.RIGHT

    # Odlot: dziób skierowany od planety

    flight_basis = Basis.looking_at(landing_dir, up_hint)

    rocket.basis = flight_basis * Basis(Vector3.RIGHT, -PI / 2.0)
    rocket.global_position = spawn_center - rocket.global_basis.y * 4.0

    ship_velocity = Vector3.ZERO
    throttle = 0.25

    cam_quat = Quaternion(flight_basis.orthonormalized())

    ship_camera.h_offset = 0.0
    ship_camera.v_offset = 0.0
    ship_camera.current = true

    player.visible = false
    crosshair.visible = false
    controls_label.visible = hud_hints

    _update_nearest()
    _select_nearest_target()

    status_label.text = "ODLOT Z: " + str(b["name"])


# ============================================================
# POWIERZCHNIA: DETEKTOR, KILOF, ODŁAMKI
# ============================================================

func _direction_word(angle: float) -> String:

    var words := [
        "PRZED TOBĄ", "PRZÓD-LEWO", "LEWO", "TYŁ-LEWO",
        "ZA TOBĄ", "TYŁ-PRAWO", "PRAWO", "PRZÓD-PRAWO"
    ]

    var index := int(roundf(angle / (PI / 4.0)))

    index = ((index % 8) + 8) % 8

    return words[index]


func _update_surface(delta: float) -> void:

    _update_camera()

    var b: Dictionary = bodies[landing_index]
    var data: Dictionary = b["surface"]

    # Animacja kilofa

    if swing_active:

        swing_t += delta / 0.42

        arms[1].rotation.x = 2.7 * sin(minf(swing_t, 1.0) * PI)

        if not swing_hit_done and swing_t >= 0.62:

            swing_hit_done = true
            _pickaxe_hit()

        if swing_t >= 1.0:
            swing_active = false

    else:

        arms[1].rotation.x = lerpf(arms[1].rotation.x, 0.5, delta * 8.0)

    # Zbieranie odłamków leżących na ziemi

    var player_pos := player.global_position + Vector3(0, 1.0, 0)
    var remaining := 0

    for entry in surface_shards:

        var shard_data: Dictionary = entry["data"]

        if not shard_data["alive"]:
            continue

        var node: Node3D = entry["node"]

        if node.global_position.distance_to(player_pos) < 3.2:

            shard_data["alive"] = false
            node.visible = false

            var value := int(b["shard_value"])

            money += value

            _gain("+$%d   ODŁAMEK (%s)" % [value, b["name"]])

            _update_counters()
            _save_progress()

        else:

            remaining += 1

    # Detektor zakopanej kuli

    if not b["collected"]:

        var orb_local: Vector3 = data["orb_pos"]
        var to_orb := (surface_root.global_position + orb_local) - player.global_position

        to_orb.y = 0.0

        var distance := to_orb.length()

        var forward := -camera_pivot.global_basis.z
        forward.y = 0.0

        var angle := forward.signed_angle_to(to_orb, Vector3.UP)

        var hint := ""

        if distance < 10.0:
            hint = "  TUŻ OBOK! KOP KILOFEM!"
        elif distance < 25.0:
            hint = "  BARDZO BLISKO!"
        elif distance < 100.0:
            hint = "  GORĄCO"

        info_label.text = (
            "DETEKTOR KULI: %d m | %s%s | ODŁAMKI: %d"
            % [int(distance), _direction_word(angle), hint, remaining]
        )

    else:

        info_label.text = "KULA ZEBRANA | ODŁAMKI POZOSTAŁE: %d | WRÓĆ DO RAKIETY" % remaining

    # Podpowiedź przy rakiecie

    var ship_pos := rocket.global_position
    var ship_distance := Vector2(player_pos.x - ship_pos.x, player_pos.z - ship_pos.z).length()

    if tymon != null and tymon.visible and _distance_to_tymon() < 4.5:

        status_label.text = "NACIŚNIJ E: ROZMOWA Z KAPITANEM TYMONEM"

    elif ship_distance < 10.0:

        status_label.text = "NACIŚNIJ E, ABY ODLECIEĆ Z: " + str(b["name"])

    else:

        status_label.text = (
            "POWIERZCHNIA: %s | GRAWITACJA: %d%% | LPM - KILOF | B - BAZA"
            % [b["name"], int(surface_gravity * 100.0)]
        )


func _start_swing() -> void:

    if swing_active:
        return

    swing_active = true
    swing_t = 0.0
    swing_hit_done = false


func _pickaxe_hit() -> void:

    var colors: Array = bodies[landing_index]["colors"]
    var dust_color: Color = colors[mini(1, colors.size() - 1)]

    var forward := -player.global_basis.z
    var target := player.global_position + forward * 1.5

    var best: Dictionary = {}
    var best_distance := 3.2

    for d in surface_diggables:

        var node: Node3D = d["node"]

        var offset := Vector2(
            node.global_position.x - target.x,
            node.global_position.z - target.z
        )

        if offset.length() < best_distance:
            best_distance = offset.length()
            best = d

    if best.is_empty():

        _spawn_dust(target, dust_color)
        return

    var hits := int(best["hits"]) + 1
    var needed := int(best["needed"])

    best["hits"] = hits

    var hit_node: Node3D = best["node"]

    _spawn_dust(hit_node.global_position + Vector3(0, 0.8, 0), dust_color)

    hit_node.scale = Vector3.ONE * lerpf(1.0, 0.55, float(hits) / float(needed))

    if hits < needed:

        _gain("KOPIESZ...  %d/%d" % [hits, needed])
        return

    if best["kind"] == "mound":
        _dig_orb(best)
    else:
        _finish_deposit(best)


func _finish_deposit(d: Dictionary) -> void:

    var node: Node3D = d["node"]
    var ref: Dictionary = d["ref"]

    ref["alive"] = false
    node.visible = false

    surface_diggables.erase(d)

    var b: Dictionary = bodies[landing_index]
    var value := int(b["shard_value"]) * 4

    money += value

    _spawn_dust(node.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.85, 0.3))
    _gain("+$%d   ZŁOŻE WYKOPANE (%s)" % [value, b["name"]])

    _update_counters()
    _save_progress()


func _dig_orb(d: Dictionary) -> void:

    var mound: Node3D = d["node"]

    mound.visible = false

    surface_diggables.erase(d)

    # Świecąca kula wynurza się z ziemi

    var orb := Node3D.new()

    surface_items.add_child(orb)
    orb.position = mound.position + Vector3(0, 0.5, 0)

    var core_mat := StandardMaterial3D.new()

    core_mat.albedo_color = Color(1.0, 0.85, 0.3)
    core_mat.emission_enabled = true
    core_mat.emission = Color(1.0, 0.8, 0.25)
    core_mat.emission_energy_multiplier = 3.5

    var core_mesh := SphereMesh.new()

    core_mesh.radius = 0.7
    core_mesh.height = 1.4
    core_mesh.radial_segments = 24
    core_mesh.rings = 12

    _add_mesh(orb, core_mesh, core_mat, Vector3.ZERO)
    _add_atmosphere(orb, 3.5, Color(1.0, 0.75, 0.2), 1.4, 2.2, false, orb)

    _spawn_dust(orb.global_position, Color(1.0, 0.85, 0.3))

    var tween := create_tween()

    tween.tween_property(
        orb, "position:y", orb.position.y + 3.5, 0.9
    ).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

    tween.tween_callback(_finish_orb_dig.bind(orb))


func _finish_orb_dig(orb: Node3D) -> void:

    _spawn_dust(orb.global_position, Color(1.0, 0.85, 0.3))

    orb.queue_free()

    _collect_body(landing_index)


func _spawn_dust(world_pos: Vector3, color: Color) -> void:

    var particles := GPUParticles3D.new()

    particles.amount = 24
    particles.lifetime = 0.9
    particles.one_shot = true
    particles.explosiveness = 0.9
    particles.emitting = true

    var process := ParticleProcessMaterial.new()

    process.direction = Vector3(0, 1, 0)
    process.spread = 55.0
    process.initial_velocity_min = 2.0
    process.initial_velocity_max = 5.0
    process.gravity = Vector3(0, -6.0 * surface_gravity, 0)
    process.scale_min = 0.5
    process.scale_max = 1.2

    particles.process_material = process

    var mat := StandardMaterial3D.new()

    mat.albedo_color = color
    mat.roughness = 1.0

    var mesh := SphereMesh.new()

    mesh.radius = 0.12
    mesh.height = 0.24
    mesh.radial_segments = 6
    mesh.rings = 3
    mesh.material = mat

    particles.draw_pass_1 = mesh

    add_child(particles)
    particles.global_position = world_pos

    get_tree().create_timer(1.5).timeout.connect(particles.queue_free)


# ============================================================
# MENU: 5 OKIEN ZAPISU (+ CZYSZCZENIE ZAPISU)
# Menu pojawia się na starcie. F10 w grze = zapis i powrót do menu.
# ============================================================

func _slot_path(slot: int) -> String:

    return "user://save_%d.cfg" % slot


func _fmt_time(seconds: float) -> String:

    var hours := int(seconds / 3600.0)
    var minutes := int(fmod(seconds, 3600.0) / 60.0)

    return "%dh %02dm" % [hours, minutes]


func _migrate_old_save() -> void:

    # Zapis z wcześniejszych wersji gry trafia do okna 1

    if FileAccess.file_exists(OLD_SAVE_PATH) and not FileAccess.file_exists(_slot_path(1)):

        DirAccess.copy_absolute(
            ProjectSettings.globalize_path(OLD_SAVE_PATH),
            ProjectSettings.globalize_path(_slot_path(1))
        )


func _slot_summary(slot: int) -> String:

    var path := _slot_path(slot)

    if not FileAccess.file_exists(path):
        return "OKNO %d  -  PUSTE" % slot

    var cfg := ConfigFile.new()

    if cfg.load(path) != OK:
        return "OKNO %d  -  USZKODZONY ZAPIS" % slot

    var collected: PackedStringArray = cfg.get_value(
        "progress", "collected", PackedStringArray()
    )

    var placed: PackedStringArray = cfg.get_value(
        "progress", "placed", PackedStringArray()
    )

    # Planeta X nie wlicza się do 33 zwykłych kul

    var collected_main := collected.size()
    var placed_main := placed.size()

    if collected.has("planet_x"):
        collected_main -= 1

    if placed.has("planet_x"):
        placed_main -= 1

    var money_value := int(cfg.get_value("progress", "money", 0))
    var equipped_index := int(cfg.get_value("progress", "equipped", 0))
    var play_seconds := float(cfg.get_value("progress", "playtime", 0.0))
    var saved_at := str(cfg.get_value("progress", "saved_at", ""))
    var vip_saved := bool(cfg.get_value("progress", "vip", false)) or placed_main >= main_total

    var ship_id := "ROU-01"

    if ships.size() > 0:
        ship_id = str(ships[clampi(equipped_index, 0, ships.size() - 1)]["id"])

    var vip_text := ""

    if vip_saved:
        vip_text = "  |  VIP"

    return (
        "OKNO %d  |  KULE %d/%d  |  STOJAK %d/%d  |  $%d  |  %s  |  CZAS %s%s\n      Zapisano: %s"
        % [slot, collected_main, main_total, placed_main, main_total,
           money_value, ship_id, _fmt_time(play_seconds), vip_text, saved_at]
    )


func _build_slot_menu() -> void:

    menu_only = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

    _migrate_old_save()

    var canvas := CanvasLayer.new()
    canvas.name = "SlotMenu"
    canvas.layer = 30

    add_child(canvas)

    var background := ColorRect.new()

    background.color = Color(0.01, 0.02, 0.06)
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    canvas.add_child(background)

    var center := CenterContainer.new()

    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    canvas.add_child(center)

    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 14)

    center.add_child(box)

    var title := Label.new()

    title.text = "REALITIES OF UNIVERSE"
    title.add_theme_font_size_override("font_size", 44)
    title.add_theme_color_override("font_color", Color(0.3, 0.8, 1.0))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    box.add_child(title)

    var subtitle := Label.new()

    subtitle.text = "SPACE SIMULATOR  -  WYBIERZ OKNO ZAPISU"
    subtitle.add_theme_font_size_override("font_size", 20)
    subtitle.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    box.add_child(subtitle)

    for slot in range(1, SLOT_COUNT + 1):

        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 12)

        box.add_child(row)

        var info := Label.new()

        info.custom_minimum_size = Vector2(760, 58)
        info.add_theme_font_size_override("font_size", 17)
        info.add_theme_color_override("font_color", Color.WHITE)
        info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

        row.add_child(info)
        slot_info_labels.append(info)

        var play := Button.new()

        play.custom_minimum_size = Vector2(160, 58)
        play.pressed.connect(_on_slot_play.bind(slot))

        row.add_child(play)
        slot_play_buttons.append(play)

        var clear := Button.new()

        clear.custom_minimum_size = Vector2(160, 58)
        clear.pressed.connect(_on_slot_clear.bind(slot))

        row.add_child(clear)
        slot_clear_buttons.append(clear)

    var footer := Label.new()

    footer.text = "WYCZYŚĆ usuwa zapis w oknie (kliknij dwa razy, aby potwierdzić).   W grze: F10 = zapisz i wróć do menu."
    footer.add_theme_font_size_override("font_size", 15)
    footer.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    box.add_child(footer)

    _mp_build_menu_fields(box)

    var quit := Button.new()

    quit.text = "WYJDŹ Z GRY"
    quit.custom_minimum_size = Vector2(200, 46)
    quit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    quit.pressed.connect(get_tree().quit)

    box.add_child(quit)

    _refresh_slot_menu()


func _refresh_slot_menu() -> void:

    for i in range(SLOT_COUNT):

        var slot := i + 1
        var exists := FileAccess.file_exists(_slot_path(slot))

        slot_info_labels[i].text = _slot_summary(slot)

        if exists:
            slot_play_buttons[i].text = "GRAJ"
        else:
            slot_play_buttons[i].text = "NOWA GRA"

        slot_clear_buttons[i].disabled = not exists

        if clear_confirm_slot == slot:
            slot_clear_buttons[i].text = "NA PEWNO?"
        else:
            slot_clear_buttons[i].text = "WYCZYŚĆ"


func _on_slot_play(slot: int) -> void:

    _mp_store_menu_fields()

    # Numer okna przeżywa przeładowanie sceny (Engine meta)

    Engine.set_meta("rou_slot", slot)

    get_tree().reload_current_scene()


func _on_slot_clear(slot: int) -> void:

    if clear_confirm_slot == slot:

        DirAccess.remove_absolute(ProjectSettings.globalize_path(_slot_path(slot)))
        clear_confirm_slot = -1

    else:

        clear_confirm_slot = slot
        get_tree().create_timer(3.0).timeout.connect(_reset_clear_confirm.bind(slot))

    _refresh_slot_menu()


func _reset_clear_confirm(slot: int) -> void:

    if clear_confirm_slot == slot:

        clear_confirm_slot = -1
        _refresh_slot_menu()


# ============================================================
# PODPISY CIAŁ NIEBIESKICH (W PROMIENIU 70 KM)
# ============================================================

func _create_body_labels() -> void:

    var canvas := CanvasLayer.new()
    canvas.name = "BodyLabels"
    canvas.layer = 2

    add_child(canvas)

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]
        var kind: String = b["kind"]

        var color := Color(0.6, 0.9, 1.0)
        var font_size := 18

        if kind == "star":
            color = Color(1.0, 0.85, 0.35)
            font_size = 22
        elif kind == "moon":
            color = Color(0.8, 0.85, 0.95)
            font_size = 15
        elif kind == "dwarf":
            color = Color(0.85, 0.7, 1.0)
            font_size = 16

        var label := Label.new()

        label.add_theme_font_size_override("font_size", font_size)
        label.add_theme_color_override("font_color", color)
        label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
        label.add_theme_constant_override("outline_size", 5)
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        label.mouse_filter = Control.MOUSE_FILTER_IGNORE
        label.visible = false

        canvas.add_child(label)
        body_labels.append(label)


func _update_body_labels() -> void:

    var allowed := (
        not on_surface
        and not in_nebula
        and (
            state == State.IDLE
            or state == State.COUNTDOWN
            or state == State.LIFTOFF
            or state == State.FLYING
            or state == State.LANDING
        )
    )

    var cam := get_viewport().get_camera_3d()

    if not allowed or cam == null:

        for label in body_labels:
            label.visible = false

        return

    var viewport_size := get_viewport().get_visible_rect().size
    var cam_pos := cam.global_position
    var focal := (viewport_size.y * 0.5) / tan(deg_to_rad(cam.fov) * 0.5)

    for i in range(bodies.size()):

        var b: Dictionary = bodies[i]
        var label: Label = body_labels[i]

        if not _body_active(b):
            label.visible = false
            continue

        var center: Vector3 = b["pos"]
        var radius: float = b["r"]

        var distance := cam_pos.distance_to(center)
        var surface_distance := distance - radius

        if surface_distance > LABEL_DISTANCE or distance < 1.0 or cam.is_position_behind(center):
            label.visible = false
            continue

        var screen := cam.unproject_position(center)

        # Podpis stoi nad tarczą ciała (rozmiar tarczy z kąta widzenia)

        var ratio := minf(radius / distance, 0.999)
        var radius_px := ratio / sqrt(1.0 - ratio * ratio) * focal

        var pos := screen + Vector2(0.0, -(radius_px + 30.0))

        # Gdy ciało zajmuje cały ekran, podpis przypinamy do góry ekranu

        if pos.y < 60.0:
            pos.y = 60.0

        if pos.x < 30.0 or pos.x > viewport_size.x - 30.0 or pos.y > viewport_size.y - 40.0:
            label.visible = false
            continue

        label.text = "%s\n%s" % [b["name"], _real_surface_text(i, distance)]
        label.position = pos - Vector2(label.size.x * 0.5, label.size.y)
        label.modulate.a = clampf((LABEL_DISTANCE - surface_distance) / 12000.0, 0.3, 1.0)
        label.visible = true


# ============================================================
# PLANETA X I PRZEPUSTKA VIP
# Przepustkę VIP dostajesz po postawieniu WSZYSTKICH kul na stojaku.
# Odblokowuje ona Planetę X (za Plutonem) z jej własną kulą i odłamkami.
# ============================================================

func _body_active(b: Dictionary) -> bool:

    return (not b["secret"]) or vip


func _count_main(key: String) -> int:

    # Liczy tylko zwykłe ciała (bez sekretnej Planety X)

    var n := 0

    for b in bodies:

        if not b["secret"] and b[key]:
            n += 1

    return n


func _apply_vip_state() -> void:

    for b in bodies:

        if b["secret"]:

            var root: Node3D = b["root"]
            root.visible = vip and not on_surface


func _grant_vip(silent: bool) -> void:

    if vip:
        return

    vip = true

    _apply_vip_state()

    if not silent:

        _toast(
            "STOJAK KOMPLETNY!\nPRZEPUSTKA VIP ODBLOKOWANA! Daleko za Plutonem pojawiła się PLANETA X. Poleć tam i wykop jej kulę!",
            14.0
        )

    _save_progress()
    _update_counters()


# ============================================================
# STATEK VIP: UFO
# ============================================================

func _create_ufo() -> void:

    ufo_model = Node3D.new()
    ufo_model.name = "UFO"
    ufo_model.position = Vector3(0, 4, 0)
    ufo_model.visible = false

    rocket.add_child(ufo_model)

    var hull_mat := StandardMaterial3D.new()

    hull_mat.albedo_color = Color(0.72, 0.76, 0.82)
    hull_mat.metallic = 0.95
    hull_mat.roughness = 0.22

    ufo_glow_mat = StandardMaterial3D.new()

    ufo_glow_mat.albedo_color = Color(0.3, 1.0, 0.8)
    ufo_glow_mat.emission_enabled = true
    ufo_glow_mat.emission = Color(0.3, 1.0, 0.8)
    ufo_glow_mat.emission_energy_multiplier = 2.0

    var dome_mat := StandardMaterial3D.new()

    dome_mat.albedo_color = Color(0.4, 0.9, 1.0, 0.45)
    dome_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    dome_mat.metallic = 0.4
    dome_mat.roughness = 0.1

    # Kadłub: górna i dolna połowa dysku

    var upper := CylinderMesh.new()

    upper.top_radius = 2.0
    upper.bottom_radius = 6.0
    upper.height = 0.9
    upper.radial_segments = 48

    _add_mesh(ufo_model, upper, hull_mat, Vector3(0, 0.45, 0))

    var lower := CylinderMesh.new()

    lower.top_radius = 6.0
    lower.bottom_radius = 2.4
    lower.height = 1.1
    lower.radial_segments = 48

    _add_mesh(ufo_model, lower, hull_mat, Vector3(0, -0.55, 0))

    # Świecący pierścień na krawędzi

    var ring := TorusMesh.new()

    ring.inner_radius = 5.7
    ring.outer_radius = 6.3
    ring.rings = 64
    ring.ring_segments = 8

    _add_mesh(ufo_model, ring, ufo_glow_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.5, 1.0))

    # Kopuła kokpitu

    var dome := SphereMesh.new()

    dome.radius = 2.3
    dome.height = 2.3
    dome.is_hemisphere = true
    dome.radial_segments = 32
    dome.rings = 16

    _add_mesh(ufo_model, dome, dome_mat, Vector3(0, 0.9, 0))

    # Świecący spód (napęd)

    var bottom := CylinderMesh.new()

    bottom.top_radius = 2.2
    bottom.bottom_radius = 2.2
    bottom.height = 0.15
    bottom.radial_segments = 32

    _add_mesh(ufo_model, bottom, ufo_glow_mat, Vector3(0, -1.15, 0))

    # Światła na krawędzi

    for i in range(8):

        var a := TAU * float(i) / 8.0

        _sphere(ufo_model, 0.22, ufo_glow_mat, Vector3(cos(a) * 5.2, 0.15, sin(a) * 5.2))

    # Nogi lądowania (widoczne tylko na ziemi)

    ufo_legs = Node3D.new()

    ufo_model.add_child(ufo_legs)

    for i in range(3):

        var leg_angle := TAU * float(i) / 3.0 + 0.5
        var lx := cos(leg_angle) * 3.4
        var lz := sin(leg_angle) * 3.4

        _cylinder(ufo_legs, 0.14, 3.2, hull_mat, Vector3(lx, -2.4, lz))
        _cylinder(ufo_legs, 0.5, 0.12, hull_mat, Vector3(lx, -4.0, lz))


func _update_ufo(delta: float) -> void:

    if not ship_is_ufo:
        return

    # Spodek leży płasko względem kierunku lotu, a na ziemi stoi poziomo

    var flying_pose := (
        state == State.FLYING
        or state == State.WARP
        or (state == State.LANDING and landing_mode == 0 and landing_phase == 0)
        or (state == State.LANDING and landing_mode == 1 and landing_phase == 1)
    )

    var target := Quaternion.IDENTITY

    if flying_pose:
        target = Quaternion(flight_basis.orthonormalized())

    ufo_quat = ufo_quat.slerp(target, 1.0 - exp(-4.0 * delta))

    ufo_model.global_basis = Basis(ufo_quat)

    ufo_legs.visible = not (flying_pose or state == State.LIFTOFF)

    ufo_glow_mat.emission_energy_multiplier = (
        1.5 + 0.4 * sin(game_time * 5.0) + engine_power_now * 3.0
    )


func _resolve_ship_collisions() -> void:

    var center := _ship_center()

    # W mgławicy statek nie wlatuje w gwiazdy Trapezu

    if in_nebula:

        var from_center := center - NEBULA_CENTER
        var nebula_distance := from_center.length()

        if nebula_distance < 350.0:

            var nebula_normal := from_center / maxf(nebula_distance, 0.001)
            var nebula_push := nebula_normal * (350.0 - nebula_distance)

            rocket.global_position += nebula_push

            var nebula_into := ship_velocity.dot(nebula_normal)

            if nebula_into < 0.0:
                ship_velocity -= nebula_normal * nebula_into

        # Cyklop jest twardy: nie da się wlecieć w jego ciało

        if boss_alive:

            var boss_center := boss_root.global_position
            var boss_offset := _ship_center() - boss_center
            var boss_distance := boss_offset.length()
            var boss_min := BOSS_RADIUS + SHIP_CLEARANCE

            if boss_distance < boss_min:

                var boss_normal := boss_offset / maxf(boss_distance, 0.001)

                rocket.global_position += boss_normal * (boss_min - boss_distance)

                var boss_into := ship_velocity.dot(boss_normal)

                if boss_into < 0.0:
                    ship_velocity -= boss_normal * boss_into

        return

    for b in bodies:

        if not _body_active(b):
            continue

        var body_center: Vector3 = b["pos"]
        var min_distance: float = float(b["r"]) + SHIP_CLEARANCE

        var offset := center - body_center
        var distance := offset.length()

        if distance < min_distance:

            var normal := offset / maxf(distance, 0.001)
            var push := normal * (min_distance - distance)

            rocket.global_position += push
            center += push

            var into := ship_velocity.dot(normal)

            if into < 0.0:
                ship_velocity -= normal * into


# ============================================================
# TELEPORT (PIERŚCIEŃ) DO MGŁAWICY ORIONA
# Pierścień wisi wysoko nad bazą (przed Tobą po starcie).
# Przeleć przez niego statkiem, a trafisz do Mgławicy Oriona.
# Z mgławicy wraca się drugim pierścieniem.
# ============================================================

func _make_portal(
    parent: Node3D,
    pos: Vector3,
    normal: Vector3,
    radius: float,
    color: Color,
    text: String,
    dest: String
) -> Node3D:

    var portal := Node3D.new()
    portal.position = pos

    parent.add_child(portal)

    # Lokalna oś Y portalu to normalna pierścienia (kierunek przelotu)

    var unit_normal := normal.normalized()

    if unit_normal.dot(Vector3.UP) < -0.999:
        portal.basis = Basis(Vector3.RIGHT, PI)
    else:
        portal.basis = Basis(Quaternion(Vector3.UP, unit_normal))

    var ring_mat := StandardMaterial3D.new()

    ring_mat.albedo_color = color
    ring_mat.emission_enabled = true
    ring_mat.emission = color
    ring_mat.emission_energy_multiplier = 3.0

    var ring_mesh := TorusMesh.new()

    ring_mesh.inner_radius = radius * 0.93
    ring_mesh.outer_radius = radius * 1.07
    ring_mesh.rings = 96
    ring_mesh.ring_segments = 12

    _add_mesh(portal, ring_mesh, ring_mat, Vector3.ZERO)

    # Wirująca tafla wewnątrz pierścienia

    var disc_mat := ShaderMaterial.new()
    disc_mat.shader = portal_shader
    disc_mat.set_shader_parameter("portal_color", color)

    var disc_mesh := PlaneMesh.new()
    disc_mesh.size = Vector2(radius * 2.0, radius * 2.0)

    _add_mesh(portal, disc_mesh, disc_mat, Vector3.ZERO)

    # Lampki wokół pierścienia

    for i in range(12):

        var a := TAU * float(i) / 12.0

        _sphere(
            portal,
            radius * 0.05,
            ring_mat,
            Vector3(cos(a) * radius, 0.0, sin(a) * radius)
        )

    var light := OmniLight3D.new()

    light.light_color = color
    light.light_energy = 4.0
    light.omni_range = radius * 8.0

    portal.add_child(light)

    # Podpis nad pierścieniem

    var label := Label3D.new()

    label.text = text
    label.font_size = 64
    label.pixel_size = radius * 0.009
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = color.lightened(0.3)
    label.outline_size = 12
    label.no_depth_test = true
    label.position = pos + Vector3(0, radius * 1.45, 0)

    parent.add_child(label)

    portals.append({"node": portal, "radius": radius, "dest": dest})

    return portal


func _create_earth_portal() -> void:

    earth_portal_root = Node3D.new()
    earth_portal_root.name = "TeleportOrion"

    add_child(earth_portal_root)

    _make_portal(
        earth_portal_root,
        EARTH_PORTAL_POS,
        Vector3(0, 0, 1),
        PORTAL_RADIUS,
        Color(1.0, 0.45, 0.9),
        "TELEPORT: MGŁAWICA ORIONA",
        "nebula"
    )


func _check_portals(prev_center: Vector3, center: Vector3) -> void:

    # Teleport działa po przecięciu płaszczyzny pierścienia (także przy dużej prędkości)

    for p in portals:

        var node: Node3D = p["node"]

        if not node.is_visible_in_tree():
            continue

        var origin := node.global_position
        var normal := node.global_basis.y

        var side_prev := normal.dot(prev_center - origin)
        var side_now := normal.dot(center - origin)

        if side_prev * side_now >= 0.0:
            continue

        var t := side_prev / (side_prev - side_now)
        var crossing := prev_center.lerp(center, t)

        if crossing.distance_to(origin) <= float(p["radius"]) * 0.95:

            _begin_warp(str(p["dest"]))
            return


func _begin_warp(dest: String) -> void:

    state = State.WARP

    warp_dest = dest
    warp_phase = 0
    warp_timer = 0.0

    fade_tint = Color(0.9, 0.6, 1.0)

    marker_label.visible = false
    land_label.visible = false
    controls_label.visible = false

    if dest == "nebula":
        _toast("TELEPORT: lecisz do Mgławicy Oriona...", 3.0)
    else:
        _toast("TELEPORT: powrót do Układu Słonecznego...", 3.0)


func _update_warp(delta: float) -> void:

    warp_timer += delta

    if warp_phase == 0:

        # Rozpędzanie przez pierścień i błysk

        var forward := -flight_basis.z

        ship_velocity = ship_velocity.move_toward(forward * 4000.0, 8000.0 * delta)

        rocket.global_position += ship_velocity * delta
        rocket.basis = flight_basis * Basis(Vector3.RIGHT, -PI / 2.0)

        _set_engine(1.0)
        _update_ship_camera(delta)

        ship_camera.fov = lerpf(ship_camera.fov, 115.0, 1.0 - exp(-5.0 * delta))

        fade_alpha = clampf(warp_timer / 1.0, 0.0, 1.0)

        if warp_timer >= 1.0:

            _do_warp()

            warp_phase = 1
            warp_timer = 0.0

    else:

        ship_velocity = Vector3.ZERO

        _update_ship_camera(delta)

        fade_alpha = 1.0 - clampf(warp_timer / 1.2, 0.0, 1.0)

        if warp_timer >= 1.2:

            fade_alpha = 0.0
            fade_tint = Color(0.0, 0.0, 0.0)

            throttle = 0.3
            controls_label.visible = hud_hints

            state = State.FLYING


func _do_warp() -> void:

    if warp_dest == "nebula":
        _enter_nebula()
    else:
        _exit_nebula()

    rocket.basis = flight_basis * Basis(Vector3.RIGHT, -PI / 2.0)
    cam_quat = Quaternion(flight_basis.orthonormalized())


func _enter_nebula() -> void:

    _ensure_nebula_world()

    in_nebula = true

    nebula_root.visible = true
    earth_portal_root.visible = false

    for other in bodies:

        var root: Node3D = other["root"]
        root.visible = false

    for k in range(nebula_shards.size()):

        var s: Dictionary = nebula_shards[k]
        var node: Node3D = s["node"]

        s["alive"] = true
        node.visible = true

    # Statek pojawia się przed pierścieniem powrotu, dziobem do środka mgławicy

    var spawn_center := NEBULA_CENTER + Vector3(0, 0, NEBULA_PORTAL_DISTANCE - 450.0)

    flight_basis = Basis.IDENTITY

    rocket.basis = flight_basis * Basis(Vector3.RIGHT, -PI / 2.0)
    rocket.global_position = spawn_center - rocket.global_basis.y * 4.0

    ship_velocity = Vector3.ZERO
    target_index = -1

    # Blaster i walka z bossem

    has_blaster = true
    blaster_cooldown = 0.0
    ship_hp = SHIP_MAX_HP
    ship_hit_timer = 0.0
    nebula_marker_boss = true

    nebula_marker_mode = 0

    _clear_combat()
    _reset_boss()
    _reset_guardians()

    var intro := "MGŁAWICA ORIONA! OTRZYMAŁEŚ BLASTER: trzymaj LPM (lub F), żeby strzelać. Pokonaj CYKLOPA (celuj w OKO, x3)! Kryształy dają +$%d. TAB zmienia znacznik." % NEBULA_SHARD_VALUE

    if blaster_level >= 1:
        intro += "\nBlaster Mk II jest aktywny: +75% obrażeń i szybsze strzały."

    if orion_unlocked:
        intro += "\nGWIAZDOZBIÓR ORIONA: zebrano %d/%d gwiazd. Pokonaj strażników i zbierz resztę (TAB: znacznik Oriona)." % [orion_claimed.size(), ORION_STAR_COUNT]

    _toast(intro, 11.0)


func _cleanup_nebula() -> void:

    in_nebula = false
    has_blaster = false

    _clear_combat()

    crosshair.visible = false

    if nebula_root != null:
        nebula_root.visible = false

    earth_portal_root.visible = true

    for other in bodies:

        var root: Node3D = other["root"]
        root.visible = _body_active(other)

    sunlight.light_color = Color.WHITE
    sunlight.light_energy = 2.0

    environment.ambient_light_color = Color(0.4, 0.45, 0.6)


func _exit_nebula() -> void:

    _cleanup_nebula()

    # Wyjście: po stronie bazy, dziobem w stronę Ziemi

    var spawn_center := EARTH_PORTAL_POS + Vector3(0, 0, 500)

    flight_basis = Basis.looking_at(Vector3(0, 0, 1), Vector3.UP)

    rocket.basis = flight_basis * Basis(Vector3.RIGHT, -PI / 2.0)
    rocket.global_position = spawn_center - rocket.global_basis.y * 4.0

    ship_velocity = Vector3.ZERO

    _update_nearest()
    _select_nearest_target()

    _toast("Wróciłeś do Układu Słonecznego.", 4.0)


func _apply_nebula_environment(ref: Vector3) -> void:

    sky_material.sky_top_color = Color(0.02, 0.0, 0.05)
    sky_material.sky_horizon_color = Color(0.1, 0.02, 0.09)
    sky_material.ground_bottom_color = Color(0.02, 0.0, 0.05)
    sky_material.ground_horizon_color = Color(0.1, 0.02, 0.09)

    environment.ambient_light_color = Color(0.5, 0.3, 0.6)
    environment.ambient_light_energy = 0.3

    # Światło pada od Trapezu (środka mgławicy) na statek

    sunlight.light_color = Color(0.85, 0.82, 1.0)
    sunlight.light_energy = 1.3

    var to_ref := ref - NEBULA_CENTER

    if to_ref.length() > 1.0:

        var light_dir := to_ref.normalized()
        var up_vector := Vector3.UP

        if absf(light_dir.y) > 0.99:
            up_vector = Vector3.RIGHT

        sunlight.global_basis = Basis.looking_at(light_dir, up_vector)

    star_material.albedo_color = Color(1, 1, 1)


# ============================================================
# MGŁAWICA ORIONA: ŚWIAT
# ============================================================

func _ensure_nebula_world() -> void:

    if nebula_root != null:
        return

    nebula_root = Node3D.new()
    nebula_root.name = "OrionNebula"
    nebula_root.position = NEBULA_CENTER
    nebula_root.visible = false

    add_child(nebula_root)

    var rng := RandomNumberGenerator.new()
    rng.seed = 4242

    _build_nebula_puffs(rng)
    _build_nebula_stars(rng)
    _build_trapezium()
    _build_nebula_shards(rng)
    _build_boss()
    _build_orion()

    nebula_return_portal = _make_portal(
        nebula_root,
        Vector3(0, 0, NEBULA_PORTAL_DISTANCE),
        Vector3(0, 0, 1),
        PORTAL_RADIUS,
        Color(0.4, 0.9, 1.0),
        "POWRÓT DO UKŁADU SŁONECZNEGO",
        "home"
    )


func _build_nebula_puffs(rng: RandomNumberGenerator) -> void:

    # Obłoki gazu (świecące, addytywne) w kolorach mgławicy emisyjnej i refleksyjnej

    var glow_quad := QuadMesh.new()
    glow_quad.size = Vector2(1.0, 1.0)

    var glow_mat := ShaderMaterial.new()
    glow_mat.shader = puff_shader
    glow_mat.set_shader_parameter("intensity", 1.0)

    glow_quad.material = glow_mat

    var count := 170

    var glow := MultiMesh.new()

    glow.transform_format = MultiMesh.TRANSFORM_3D
    glow.use_colors = true
    glow.mesh = glow_quad
    glow.instance_count = count

    var palette := [
        Color(1.0, 0.2, 0.4),
        Color(0.95, 0.25, 0.65),
        Color(0.6, 0.25, 0.95),
        Color(0.25, 0.45, 1.0)
    ]

    for i in range(count):

        var pos := Vector3(
            rng.randfn(0.0, 5200.0),
            rng.randfn(0.0, 2600.0),
            rng.randfn(0.0, 5200.0)
        )

        var dist := pos.length()

        var color := Color(1.0, 0.8, 0.85)

        if dist < 2200.0:

            # Jasny rdzeń: biało-pomarańczowy

            color = Color(1.0, 0.85, 0.9).lerp(Color(1.0, 0.55, 0.25), rng.randf())

        else:

            var picked: Color = palette[rng.randi_range(0, palette.size() - 1)]
            color = picked

        color.a = rng.randf_range(0.15, 0.4)

        var size := rng.randf_range(2500.0, 9000.0) * (1.0 - clampf(dist / 18000.0, 0.0, 0.6))

        glow.set_instance_transform(
            i,
            Transform3D(Basis.from_scale(Vector3(size, size, size)), pos)
        )

        glow.set_instance_color(i, color)

    var glow_instance := MultiMeshInstance3D.new()

    glow_instance.multimesh = glow
    glow_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    nebula_root.add_child(glow_instance)

    # Ciemne pasma pyłu (odejmują światło)

    var dark_quad := QuadMesh.new()
    dark_quad.size = Vector2(1.0, 1.0)

    var dark_mat := ShaderMaterial.new()
    dark_mat.shader = dark_shader

    dark_quad.material = dark_mat

    var dark_count := 28

    var dark := MultiMesh.new()

    dark.transform_format = MultiMesh.TRANSFORM_3D
    dark.use_colors = true
    dark.mesh = dark_quad
    dark.instance_count = dark_count

    for i in range(dark_count):

        var pos := Vector3(
            rng.randfn(0.0, 3500.0),
            rng.randfn(0.0, 1200.0),
            rng.randf_range(-3000.0, 6000.0)
        )

        # Ciemny pył odejmuje światło, więc nie może leżeć na drodze do Cyklopa

        var lateral := Vector2(pos.x, pos.y * 2.0)

        if lateral.length() < 6500.0 and pos.z < 7000.0:

            var push_dir := Vector2.RIGHT

            if lateral.length() > 1.0:
                push_dir = lateral.normalized()

            var push_dist := 6500.0 + fmod(absf(pos.z), 1500.0)

            pos.x = push_dir.x * push_dist
            pos.y = push_dir.y * push_dist * 0.5

        var size := rng.randf_range(2500.0, 6000.0)

        dark.set_instance_transform(
            i,
            Transform3D(Basis.from_scale(Vector3(size, size, size)), pos)
        )

        dark.set_instance_color(i, Color(1.0, 1.0, 1.0, rng.randf_range(0.25, 0.5)))

    var dark_instance := MultiMeshInstance3D.new()

    dark_instance.multimesh = dark
    dark_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    nebula_root.add_child(dark_instance)


func _build_nebula_stars(rng: RandomNumberGenerator) -> void:

    var quad := QuadMesh.new()
    quad.size = Vector2(1.0, 1.0)

    var mat := ShaderMaterial.new()
    mat.shader = sprite_shader

    quad.material = mat

    var count := 1300

    var multi := MultiMesh.new()

    multi.transform_format = MultiMesh.TRANSFORM_3D
    multi.use_colors = true
    multi.mesh = quad
    multi.instance_count = count

    var colors := [
        Color(1.0, 1.0, 1.0),
        Color(0.7, 0.8, 1.0),
        Color(0.55, 0.7, 1.0),
        Color(1.0, 0.95, 0.7),
        Color(1.0, 0.7, 0.55)
    ]

    for i in range(count):

        var direction := Vector3(
            rng.randf_range(-1.0, 1.0),
            rng.randf_range(-1.0, 1.0),
            rng.randf_range(-1.0, 1.0)
        ).normalized()

        # Gęściej przy środku mgławicy

        var pos := direction * 32000.0 * pow(rng.randf(), 0.7)

        var size := rng.randf_range(120.0, 420.0)

        if rng.randf() < 0.04:
            size *= 3.0

        var picked: Color = colors[rng.randi_range(0, colors.size() - 1)]

        multi.set_instance_transform(
            i,
            Transform3D(Basis.from_scale(Vector3(size, size, size)), pos)
        )

        multi.set_instance_color(i, picked)

    var instance := MultiMeshInstance3D.new()

    instance.multimesh = multi
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    nebula_root.add_child(instance)


func _build_trapezium() -> void:

    # Trapez Oriona: cztery jasne, młode gwiazdy w środku mgławicy

    var star_mat := StandardMaterial3D.new()

    star_mat.albedo_color = Color(0.75, 0.85, 1.0)
    star_mat.emission_enabled = true
    star_mat.emission = Color(0.7, 0.85, 1.0)
    star_mat.emission_energy_multiplier = 6.0

    var sprite_mesh := QuadMesh.new()
    sprite_mesh.size = Vector2(1.0, 1.0)

    var sprite_mat := ShaderMaterial.new()
    sprite_mat.shader = sprite_shader
    sprite_mat.set_shader_parameter("tint", Color(0.8, 0.9, 1.0))

    sprite_mesh.material = sprite_mat

    var positions := [
        Vector3(300, 60, 220),
        Vector3(-340, -40, 180),
        Vector3(60, 90, -330),
        Vector3(-120, -70, -150)
    ]

    for i in range(positions.size()):

        var pos: Vector3 = positions[i]

        _sphere(nebula_root, 45.0, star_mat, pos)

        var sprite := MeshInstance3D.new()

        sprite.mesh = sprite_mesh
        sprite.position = pos
        sprite.scale = Vector3.ONE * 1400.0
        sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

        nebula_root.add_child(sprite)

    var light := OmniLight3D.new()

    light.light_color = Color(0.7, 0.8, 1.0)
    light.light_energy = 8.0
    light.omni_range = 40000.0

    nebula_root.add_child(light)

    var title := Label3D.new()

    title.text = "MGŁAWICA ORIONA"
    title.font_size = 96
    title.pixel_size = 6.0
    title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    title.modulate = Color(1.0, 0.6, 0.85)
    title.outline_size = 16
    title.no_depth_test = true
    title.position = Vector3(0, 5500, 0)

    nebula_root.add_child(title)


func _build_nebula_shards(rng: RandomNumberGenerator) -> void:

    var color := _shard_color(NEBULA_SHARD_VALUE)
    var mat := _shard_material(color)

    var crystal_mesh := SphereMesh.new()

    crystal_mesh.radius = 14.0
    crystal_mesh.height = 42.0
    crystal_mesh.radial_segments = 4
    crystal_mesh.rings = 2

    nebula_shards.clear()

    for i in range(30):

        var direction := Vector3(
            rng.randf_range(-1.0, 1.0),
            rng.randf_range(-0.5, 0.5),
            rng.randf_range(-1.0, 1.0)
        ).normalized()

        var pos := direction * rng.randf_range(1500.0, 12000.0)

        var node := Node3D.new()

        nebula_root.add_child(node)
        node.position = pos

        _add_mesh(node, crystal_mesh, mat, Vector3.ZERO)
        _add_atmosphere(node, 90.0, color, 1.3, 1.8, false, node)

        nebula_shards.append({"node": node, "alive": true})


func _nebula_shards_alive() -> int:

    var alive := 0

    for k in range(nebula_shards.size()):

        var s: Dictionary = nebula_shards[k]

        if s["alive"]:
            alive += 1

    return alive


func _check_nebula_shards(center: Vector3) -> void:

    var radius := _stat("pickup")

    for k in range(nebula_shards.size()):

        var s: Dictionary = nebula_shards[k]

        if not s["alive"]:
            continue

        var node: Node3D = s["node"]

        if node.global_position.distance_to(center) < radius:

            s["alive"] = false
            node.visible = false

            money += NEBULA_SHARD_VALUE

            _gain("+$%d   KRYSZTAŁ MGŁAWICY" % NEBULA_SHARD_VALUE)

            _update_counters()
            _save_progress()


func _place_marker(pos: Vector3, title: String, real_per_game: float = 0.0) -> void:

    var distance := _ship_center().distance_to(pos)

    var viewport_size := get_viewport().get_visible_rect().size
    var screen := ship_camera.unproject_position(pos)

    if ship_camera.is_position_behind(pos):
        screen = viewport_size - screen

    var margin := 70.0

    screen.x = clampf(screen.x, margin, viewport_size.x - margin)
    screen.y = clampf(screen.y, margin, viewport_size.y - margin)

    var distance_text := _fmt_distance(distance)

    if real_per_game > 0.0:
        distance_text = _fmt_real(distance * real_per_game)

    marker_label.text = "[ %s ]\n%s" % [title, distance_text]
    marker_label.position = screen - marker_label.size * 0.5
    marker_label.visible = true


# ============================================================
# BOSS W MGŁAWICY ORIONA: CYKLOP (JEDNO OKO) + BLASTER
# Po wlocie do mgławicy dostajesz blaster (LPM lub F = strzał).
# Trafienie w OKO zadaje potrójne obrażenia.
# ============================================================

func _build_boss() -> void:

    boss_root = Node3D.new()
    boss_root.name = "Cyklop"
    boss_root.position = BOSS_ANCHOR

    nebula_root.add_child(boss_root)

    # Ciało: purpurowe, żywe mięso z lekkim blaskiem

    boss_body_mat = StandardMaterial3D.new()

    boss_body_mat.albedo_color = Color(0.55, 0.14, 0.5)
    boss_body_mat.roughness = 0.55
    boss_body_mat.emission_enabled = true
    boss_body_mat.emission = Color(1.0, 0.2, 0.55)
    boss_body_mat.emission_energy_multiplier = BOSS_GLOW_BASE

    var body_mesh := SphereMesh.new()

    body_mesh.radius = 450.0
    body_mesh.height = 900.0
    body_mesh.radial_segments = 64
    body_mesh.rings = 32

    _add_mesh(boss_root, body_mesh, boss_body_mat, Vector3.ZERO)

    # Poświata wokół ciała i świecąca latarnia, dzięki której Cyklopa widać z daleka

    var aura := _add_atmosphere(boss_root, 450.0 * 1.12, Color(1.0, 0.25, 0.6), 2.0, 2.6, false, boss_root)
    boss_aura_mat = aura.material_override as ShaderMaterial

    var beacon := MeshInstance3D.new()

    beacon.mesh = _make_flare(Color(1.0, 0.35, 0.65))
    beacon.scale = Vector3.ONE * 3800.0
    beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    boss_root.add_child(beacon)

    # Kolce na tylnej półkuli (oko patrzy w stronę -Z)

    var spike_mat := StandardMaterial3D.new()

    spike_mat.albedo_color = Color(0.15, 0.03, 0.2)
    spike_mat.roughness = 0.4
    spike_mat.metallic = 0.3
    spike_mat.emission_enabled = true
    spike_mat.emission = Color(0.6, 0.1, 0.45)
    spike_mat.emission_energy_multiplier = 0.8

    var spike_mesh := CylinderMesh.new()

    spike_mesh.top_radius = 0.0
    spike_mesh.bottom_radius = 70.0
    spike_mesh.height = 380.0
    spike_mesh.radial_segments = 8

    var spike_rng := RandomNumberGenerator.new()
    spike_rng.seed = 99

    for i in range(16):

        var dir := Vector3(
            spike_rng.randf_range(-1.0, 1.0),
            spike_rng.randf_range(-1.0, 1.0),
            spike_rng.randf_range(0.2, 1.0)
        ).normalized()

        var spike := _surface_node(boss_root, dir, 640.0)

        _add_mesh(spike, spike_mesh, spike_mat, Vector3.ZERO)

    # Jedno wielkie oko (obraca się w stronę statku)

    boss_eye_pivot = Node3D.new()

    boss_root.add_child(boss_eye_pivot)

    var eyeball_mat := StandardMaterial3D.new()

    eyeball_mat.albedo_color = Color(0.96, 0.9, 0.92)
    eyeball_mat.roughness = 0.2
    eyeball_mat.emission_enabled = true
    eyeball_mat.emission = Color(1.0, 0.85, 0.9)
    eyeball_mat.emission_energy_multiplier = 0.25

    var eyeball_mesh := SphereMesh.new()

    eyeball_mesh.radius = 280.0
    eyeball_mesh.height = 560.0
    eyeball_mesh.radial_segments = 48
    eyeball_mesh.rings = 24

    _add_mesh(boss_eye_pivot, eyeball_mesh, eyeball_mat, Vector3(0, 0, -250))

    boss_iris_mat = StandardMaterial3D.new()

    boss_iris_mat.albedo_color = Color(0.3, 0.9, 1.0)
    boss_iris_mat.emission_enabled = true
    boss_iris_mat.emission = Color(0.3, 0.9, 1.0)
    boss_iris_mat.emission_energy_multiplier = 2.0

    var unit_sphere := SphereMesh.new()

    unit_sphere.radius = 1.0
    unit_sphere.height = 2.0
    unit_sphere.radial_segments = 32
    unit_sphere.rings = 16

    _add_mesh(
        boss_eye_pivot, unit_sphere, boss_iris_mat,
        Vector3(0, 0, -515), Vector3.ZERO, Vector3(150, 150, 45)
    )

    var pupil_mat := StandardMaterial3D.new()

    pupil_mat.albedo_color = Color(0.0, 0.0, 0.0)
    pupil_mat.roughness = 0.1

    _add_mesh(
        boss_eye_pivot, unit_sphere, pupil_mat,
        Vector3(0, 0, -540), Vector3.ZERO, Vector3(70, 70, 30)
    )

    # Kula energii, która rośnie przed każdym atakiem

    boss_charge_mat = StandardMaterial3D.new()

    boss_charge_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    boss_charge_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    boss_charge_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    boss_charge_mat.albedo_color = Color(1.0, 0.5, 0.2, 0.85)

    boss_charge_node = MeshInstance3D.new()

    boss_charge_node.mesh = unit_sphere
    boss_charge_node.material_override = boss_charge_mat
    boss_charge_node.position = Vector3(0, 0, -600)
    boss_charge_node.visible = false
    boss_charge_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    boss_eye_pivot.add_child(boss_charge_node)

    boss_light = OmniLight3D.new()

    boss_light.position = Vector3(0, 0, -750)
    boss_light.light_color = Color(0.3, 0.9, 1.0)
    boss_light.light_energy = 5.0
    boss_light.omni_range = 7000.0

    boss_eye_pivot.add_child(boss_light)

    var title := Label3D.new()

    title.text = "CYKLOP MGŁAWICY"
    title.font_size = 80
    title.pixel_size = 3.5
    title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    title.modulate = Color(1.0, 0.4, 0.5)
    title.outline_size = 14
    title.no_depth_test = true
    title.position = Vector3(0, 900, 0)

    boss_root.add_child(title)

    # Pociski: blaster gracza (jasne, długie smugi) i kule Cyklopa

    bolt_mat = StandardMaterial3D.new()

    bolt_mat.albedo_color = Color(0.85, 1.0, 1.0)
    bolt_mat.emission_enabled = true
    bolt_mat.emission = Color(0.6, 1.0, 1.0)
    bolt_mat.emission_energy_multiplier = 14.0

    bolt_mesh = CylinderMesh.new()

    bolt_mesh.top_radius = 0.9
    bolt_mesh.bottom_radius = 0.9
    bolt_mesh.height = 56.0
    bolt_mesh.radial_segments = 12

    bolt_glow_mat = StandardMaterial3D.new()

    bolt_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    bolt_glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    bolt_glow_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    bolt_glow_mat.albedo_color = Color(0.2, 0.9, 1.0, 0.35)

    bolt_glow_mesh = CylinderMesh.new()

    bolt_glow_mesh.top_radius = 3.4
    bolt_glow_mesh.bottom_radius = 3.4
    bolt_glow_mesh.height = 64.0
    bolt_glow_mesh.radial_segments = 12

    bolt_flare_mesh = _make_flare(Color(0.4, 1.0, 1.0))

    # Blaster Mk II: złote, grubsze pociski

    bolt2_mat = StandardMaterial3D.new()

    bolt2_mat.albedo_color = Color(1.0, 0.95, 0.7)
    bolt2_mat.emission_enabled = true
    bolt2_mat.emission = Color(1.0, 0.75, 0.2)
    bolt2_mat.emission_energy_multiplier = 18.0

    bolt2_mesh = CylinderMesh.new()

    bolt2_mesh.top_radius = 1.3
    bolt2_mesh.bottom_radius = 1.3
    bolt2_mesh.height = 70.0
    bolt2_mesh.radial_segments = 12

    bolt2_glow_mat = StandardMaterial3D.new()

    bolt2_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    bolt2_glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    bolt2_glow_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    bolt2_glow_mat.albedo_color = Color(1.0, 0.6, 0.1, 0.4)

    bolt2_glow_mesh = CylinderMesh.new()

    bolt2_glow_mesh.top_radius = 5.0
    bolt2_glow_mesh.bottom_radius = 5.0
    bolt2_glow_mesh.height = 80.0
    bolt2_glow_mesh.radial_segments = 12

    bolt2_flare_mesh = _make_flare(Color(1.0, 0.75, 0.25))

    boss_shot_mat = StandardMaterial3D.new()

    boss_shot_mat.albedo_color = Color(1.0, 0.4, 0.2)
    boss_shot_mat.emission_enabled = true
    boss_shot_mat.emission = Color(1.0, 0.35, 0.15)
    boss_shot_mat.emission_energy_multiplier = 8.0

    boss_shot_mesh = SphereMesh.new()

    boss_shot_mesh.radius = 30.0
    boss_shot_mesh.height = 60.0
    boss_shot_mesh.radial_segments = 16
    boss_shot_mesh.rings = 8

    boss_homing_mat = StandardMaterial3D.new()

    boss_homing_mat.albedo_color = Color(0.8, 0.3, 1.0)
    boss_homing_mat.emission_enabled = true
    boss_homing_mat.emission = Color(0.85, 0.3, 1.0)
    boss_homing_mat.emission_energy_multiplier = 8.0

    boss_homing_mesh = SphereMesh.new()

    boss_homing_mesh.radius = 44.0
    boss_homing_mesh.height = 88.0
    boss_homing_mesh.radial_segments = 16
    boss_homing_mesh.rings = 8

    boss_flare_mesh = _make_flare(Color(1.0, 0.45, 0.2))
    boss_flare_homing_mesh = _make_flare(Color(0.85, 0.35, 1.0))

    _reset_boss()


func _reset_boss() -> void:

    boss_hp = BOSS_MAX_HP
    boss_alive = true
    boss_phase = 1
    boss_time = 0.0
    boss_fire_timer = 3.0
    boss_hit_flash = 0.0
    boss_burst_left = 0
    boss_burst_timer = 0.0
    boss_next_attack = "aimed"

    boss_root.visible = true

    _set_iris(Color(0.3, 0.9, 1.0), 2.0)


func _set_iris(color: Color, energy: float) -> void:

    boss_iris_mat.albedo_color = color
    boss_iris_mat.emission = color
    boss_iris_mat.emission_energy_multiplier = energy

    boss_light.light_color = color

    if boss_aura_mat != null:
        boss_aura_mat.set_shader_parameter("glow_color", color.lerp(Color(1.0, 0.25, 0.6), 0.5))


func _update_boss(delta: float) -> void:

    boss_time += delta

    # Powolne unoszenie się po okręgu wokół kotwicy

    boss_root.position = BOSS_ANCHOR + Vector3(
        sin(boss_time * 0.12) * 1800.0,
        sin(boss_time * 0.09) * 500.0,
        cos(boss_time * 0.1) * 1800.0
    )

    # Oko śledzi statek

    var ship := _ship_center()
    var eye_position := boss_eye_pivot.global_position
    var to_ship := ship - eye_position

    if to_ship.length() > 1.0:

        var target_basis := Basis.looking_at(to_ship.normalized(), Vector3.UP)

        var current_quat := Quaternion(boss_eye_pivot.global_basis.orthonormalized())
        var target_quat := Quaternion(target_basis)

        boss_eye_pivot.global_basis = Basis(
            current_quat.slerp(target_quat, 1.0 - exp(-3.0 * delta))
        )

    # Błysk po trafieniu

    boss_hit_flash = maxf(boss_hit_flash - delta * 3.0, 0.0)
    boss_body_mat.emission_energy_multiplier = BOSS_GLOW_BASE + 3.0 * boss_hit_flash

    # Fazy walki zależą od zdrowia

    var ratio := boss_hp / BOSS_MAX_HP
    var new_phase := 1

    if ratio <= 0.3:
        new_phase = 3
    elif ratio <= 0.6:
        new_phase = 2

    if new_phase != boss_phase:

        boss_phase = new_phase

        if boss_phase == 2:
            _set_iris(Color(1.0, 0.6, 0.2), 3.0)
            _toast("FAZA 2! Cyklop strzela salwami po trzy kule!", 4.0)
        else:
            _set_iris(Color(1.0, 0.15, 0.15), 4.0)
            _toast("FAZA 3! Cyklop szaleje!", 4.0)

    boss_charge_node.visible = false

    if state != State.FLYING:
        return

    # Atak (tylko z bliska)

    var distance := boss_root.global_position.distance_to(ship)

    if distance > 9000.0:
        return

    # Seria: kolejne celne strzały jeden po drugim

    if boss_burst_left > 0:

        boss_burst_timer -= delta

        if boss_burst_timer <= 0.0:

            boss_burst_left -= 1
            boss_burst_timer = 0.2 if boss_phase == 2 else 0.15

            _boss_attack_aimed()

    boss_fire_timer -= delta

    # Ostrzeżenie: kula energii przed okiem rośnie i rozjaśnia się tuż przed atakiem

    if boss_fire_timer < BOSS_CHARGE_TIME:

        var charge := 1.0 - maxf(boss_fire_timer, 0.0) / BOSS_CHARGE_TIME

        boss_charge_node.visible = true
        boss_charge_node.scale = Vector3.ONE * (12.0 + 150.0 * charge)

        if boss_next_attack == "homing":
            boss_charge_mat.albedo_color = Color(0.9, 0.3, 1.0, 0.85)
        else:
            boss_charge_mat.albedo_color = Color(1.0, 0.5, 0.2, 0.85)

        boss_iris_mat.emission_energy_multiplier = 2.0 + float(boss_phase) + charge * 6.0

    else:

        boss_iris_mat.emission_energy_multiplier = 2.0 + float(boss_phase)

    if boss_fire_timer <= 0.0:
        _boss_fire()


func _boss_origin() -> Vector3:

    var eye_dir := -boss_eye_pivot.global_basis.z

    return boss_eye_pivot.global_position + eye_dir * (BOSS_RADIUS + 20.0)


func _boss_shot_speed() -> float:

    return 650.0 + 150.0 * float(boss_phase)


func _boss_lead_target(origin: Vector3, speed: float) -> Vector3:

    # Celowanie z wyprzedzeniem (ograniczone, żeby dało się uniknąć kul)

    var ship := _ship_center()
    var travel := minf(origin.distance_to(ship) / speed, 2.5)

    return ship + ship_velocity.limit_length(400.0) * travel


func _boss_side_axes(aim: Vector3) -> Array:

    var side := aim.cross(Vector3.UP)

    if side.length() < 0.1:
        side = Vector3.RIGHT

    side = side.normalized()

    return [side, side.cross(aim).normalized()]


func _boss_pick_attack() -> String:

    var roll := randf()

    if boss_phase == 1:

        if roll < 0.65:
            return "aimed"

        return "fan"

    if boss_phase == 2:

        if roll < 0.3:
            return "fan"
        if roll < 0.55:
            return "burst"
        if roll < 0.8:
            return "homing"

        return "aimed"

    if roll < 0.3:
        return "fan"
    if roll < 0.6:
        return "burst"

    return "homing"


func _boss_fire() -> void:

    match boss_next_attack:
        "fan":
            _boss_attack_fan()
        "burst":
            _boss_attack_burst()
        "homing":
            _boss_attack_homing()
        _:
            _boss_attack_aimed()

    boss_next_attack = _boss_pick_attack()

    if boss_phase == 1:
        boss_fire_timer = 2.3
    elif boss_phase == 2:
        boss_fire_timer = 2.0
    else:
        boss_fire_timer = 1.7


func _boss_attack_aimed() -> void:

    # Pojedyncza kula prosto w statek (z wyprzedzeniem)

    var origin := _boss_origin()
    var speed := _boss_shot_speed()
    var target := _boss_lead_target(origin, speed)

    _spawn_boss_shot(origin, (target - origin).normalized() * speed)


func _boss_attack_fan() -> void:

    # Wachlarz: kule w odstępach ok. 130 m. Trzeba zrobić unik w bok, w górę albo po skosie.

    var origin := _boss_origin()
    var speed := _boss_shot_speed()
    var target := _boss_lead_target(origin, speed)

    var aim := (target - origin).normalized()
    var pair := _boss_side_axes(aim)

    var side: Vector3 = pair[0]
    var up_side: Vector3 = pair[1]

    var axes := [side, up_side, (side + up_side).normalized(), (side - up_side).normalized()]
    var axis: Vector3 = axes[randi() % axes.size()]

    var count := 3

    if boss_phase == 2:
        count = 5
    elif boss_phase >= 3:
        count = 7

    for k in range(count):

        var offset := float(k) - float(count - 1) * 0.5
        var point := target + axis * offset * 130.0

        _spawn_boss_shot(origin, (point - origin).normalized() * speed)


func _boss_attack_burst() -> void:

    # Seria: kilka celnych kul jedna za drugą, trzeba ciągle zmieniać kierunek lotu

    var total := 3

    if boss_phase >= 3:
        total = 5

    _boss_attack_aimed()

    boss_burst_left = total - 1
    boss_burst_timer = 0.2 if boss_phase == 2 else 0.15


func _boss_attack_homing() -> void:

    # Fioletowe kule naprowadzające. Można je zestrzelić blasterem.

    var origin := _boss_origin()
    var aim := (_ship_center() - origin).normalized()
    var pair := _boss_side_axes(aim)

    var side: Vector3 = pair[0]
    var up_side: Vector3 = pair[1]

    var count := 2

    if boss_phase >= 3:
        count = 4

    for k in range(count):

        var spread := (side * randf_range(-1.0, 1.0) + up_side * randf_range(-1.0, 1.0)) * 0.3

        _spawn_boss_shot(origin, (aim + spread).normalized() * 380.0, true)

    _gain("POCISKI NAPROWADZANE!  ZESTRZEL JE BLASTEREM")


func _make_flare(tint: Color) -> QuadMesh:

    var mesh := QuadMesh.new()
    mesh.size = Vector2(1.0, 1.0)

    var mat := ShaderMaterial.new()

    mat.shader = sprite_shader
    mat.set_shader_parameter("tint", tint)

    mesh.material = mat

    return mesh


func _spawn_boss_shot(origin: Vector3, velocity: Vector3, homing: bool = false, size_scale: float = 1.0, dmg_override: float = -1.0) -> void:

    var node := Node3D.new()

    add_child(node)
    node.global_position = origin

    var radius := 30.0
    var color := Color(1.0, 0.35, 0.15)
    var mesh: Mesh = boss_shot_mesh
    var mat: Material = boss_shot_mat
    var flare: Mesh = boss_flare_mesh
    var damage := 12.0 + 3.0 * float(boss_phase)
    var life := 12.0

    if homing:

        radius = 44.0
        color = Color(0.85, 0.3, 1.0)
        mesh = boss_homing_mesh
        mat = boss_homing_mat
        flare = boss_flare_homing_mesh
        damage = 9.0 + 3.0 * float(boss_phase)
        life = 8.0

    radius *= size_scale

    if dmg_override > 0.0:
        damage = dmg_override

    _add_mesh(node, mesh, mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * size_scale)
    _add_atmosphere(node, radius * 4.0, color, 1.3, 2.6, false, node)

    var sprite := MeshInstance3D.new()

    sprite.mesh = flare
    sprite.scale = Vector3.ONE * radius * 9.0
    sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    node.add_child(sprite)

    boss_shots.append({
        "node": node,
        "vel": velocity,
        "life": life,
        "homing": homing,
        "hit_r": radius + 12.0,
        "dmg": damage
    })


func _spawn_burst(world_pos: Vector3, color: Color, size: float, duration: float = 0.5) -> void:

    # Widoczny rozbłysk (trafienia, wybuchy), skalowany do odległości walki

    if burst_mesh == null:

        burst_mesh = SphereMesh.new()

        burst_mesh.radius = 1.0
        burst_mesh.height = 2.0
        burst_mesh.radial_segments = 16
        burst_mesh.rings = 8

    var mat := StandardMaterial3D.new()

    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    mat.albedo_color = Color(color.r, color.g, color.b, 0.9)

    var node := MeshInstance3D.new()

    node.mesh = burst_mesh
    node.material_override = mat
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    add_child(node)

    node.global_position = world_pos
    node.scale = Vector3.ONE * size * 0.15

    var tween := create_tween()

    tween.set_parallel(true)
    tween.tween_property(node, "scale", Vector3.ONE * size, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tween.tween_property(mat, "albedo_color:a", 0.0, duration)
    tween.chain().tween_callback(node.queue_free)


func _fire_blaster() -> void:

    var forward := -flight_basis.z
    var right := flight_basis.x

    var side := 1.6

    if not blaster_side:
        side = -1.6

    blaster_side = not blaster_side

    var origin := _ship_center() + forward * 30.0 + right * side

    var node := Node3D.new()

    add_child(node)

    var bolt_basis := Basis.IDENTITY

    if forward.dot(Vector3.UP) < -0.999:
        bolt_basis = Basis(Vector3.RIGHT, PI)
    else:
        bolt_basis = Basis(Quaternion(Vector3.UP, forward))

    node.global_transform = Transform3D(bolt_basis, origin)

    # Biały rdzeń, błękitna poświata i flara na czubku (Mk II: złote)

    var mk2 := blaster_level >= 1

    var core := MeshInstance3D.new()

    core.mesh = bolt2_mesh if mk2 else bolt_mesh
    core.material_override = bolt2_mat if mk2 else bolt_mat
    core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    node.add_child(core)

    var glow := MeshInstance3D.new()

    glow.mesh = bolt2_glow_mesh if mk2 else bolt_glow_mesh
    glow.material_override = bolt2_glow_mat if mk2 else bolt_glow_mat
    glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    node.add_child(glow)

    var flare := MeshInstance3D.new()

    flare.mesh = bolt2_flare_mesh if mk2 else bolt_flare_mesh
    flare.position = Vector3(0.0, 28.0, 0.0)
    flare.scale = Vector3.ONE * 110.0
    flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

    node.add_child(flare)

    _spawn_burst(origin, Color(1.0, 0.8, 0.3) if mk2 else Color(0.5, 1.0, 1.0), 30.0, 0.18)

    bolts.append({
        "node": node,
        "vel": forward * BOLT_SPEED + ship_velocity,
        "life": BOLT_LIFE
    })


func _hit_boss(hit_pos: Vector3) -> void:

    var center := boss_root.global_position
    var eye_dir := -boss_eye_pivot.global_basis.z

    var to_hit := (hit_pos - center).normalized()

    # Trafienie w oko (stożek ok. 31 stopni od kierunku wzroku) = x3

    var critical := to_hit.dot(eye_dir) > cos(0.55)

    var damage := _blaster_damage()

    if critical:
        damage *= 3.0

    boss_hp = maxf(boss_hp - damage, 0.0)
    boss_hit_flash = 1.0

    if critical:

        _gain("TRAFIENIE W OKO!  -%d" % int(damage))
        _spawn_burst(hit_pos, Color(1.0, 0.9, 0.5), 110.0, 0.35)

    else:

        _spawn_burst(hit_pos, Color(0.5, 1.0, 1.0), 55.0, 0.25)

    if boss_hp <= 0.0:
        _boss_defeated()


func _boss_defeated() -> void:

    boss_alive = false
    boss_root.visible = false

    var boss_pos := boss_root.global_position

    # Wybuch: kilka rozbłysków wokół miejsca zniszczenia

    _spawn_burst(boss_pos, Color(1.0, 0.9, 0.7), 1400.0, 1.4)

    for k in range(10):

        var offset := Vector3(
            randf_range(-350.0, 350.0),
            randf_range(-350.0, 350.0),
            randf_range(-350.0, 350.0)
        )

        var blast_size := randf_range(350.0, 900.0)
        var blast_color := Color(1.0, randf_range(0.3, 0.7), 0.25)

        get_tree().create_timer(0.08 * float(k)).timeout.connect(
            _spawn_burst.bind(boss_pos + offset, blast_color, blast_size, 1.1)
        )

    _clear_boss_shots()

    money += BOSS_REWARD

    _update_counters()
    _save_progress()

    var unlock_text := ""

    if not orion_unlocked:

        _unlock_orion()

        unlock_text = "\nGWIAZDOZBIÓR ORIONA ODBLOKOWANY! Każdą z %d gwiazd strzeże wróg. Pokonaj strażnika i wleć w gwiazdę. TAB: znacznik Oriona." % ORION_STAR_COUNT

    _toast(
        "CYKLOP POKONANY!   +$%d\nWróć do mgławicy ponownie, a Cyklop odrodzi się z pełnym zdrowiem." % BOSS_REWARD + unlock_text,
        12.0
    )


func _damage_ship(amount: float) -> void:

    ship_hp = maxf(ship_hp - amount, 0.0)
    ship_hit_timer = 0.0
    damage_flash = 0.45

    if ship_hp <= 0.0:
        _ship_destroyed()


func _ship_destroyed() -> void:

    ship_hp = SHIP_MAX_HP
    damage_flash = 0.9

    _clear_boss_shots()

    # Odrodzenie przy pierścieniu powrotu, Cyklop odzyskuje 10% zdrowia

    var spawn_center := NEBULA_CENTER + Vector3(0, 0, NEBULA_PORTAL_DISTANCE - 450.0)

    flight_basis = Basis.IDENTITY

    rocket.basis = flight_basis * Basis(Vector3.RIGHT, -PI / 2.0)
    rocket.global_position = spawn_center - rocket.global_basis.y * 4.0

    ship_velocity = Vector3.ZERO
    cam_quat = Quaternion(flight_basis)

    boss_hp = minf(boss_hp + BOSS_MAX_HP * 0.1, BOSS_MAX_HP)
    boss_burst_left = 0

    _toast("STATEK ZNISZCZONY! Odradzasz się przy pierścieniu powrotu.", 6.0)


func _clear_boss_shots() -> void:

    for shot in boss_shots:

        var node: Node3D = shot["node"]
        node.queue_free()

    boss_shots.clear()


func _clear_combat() -> void:

    for bolt in bolts:

        var node: Node3D = bolt["node"]
        node.queue_free()

    bolts.clear()

    _clear_boss_shots()


func _update_combat(delta: float) -> void:

    damage_flash = maxf(damage_flash - delta * 1.5, 0.0)

    if not in_nebula and bolts.is_empty() and boss_shots.is_empty():
        return

    # Pociski gracza

    var i := bolts.size() - 1

    while i >= 0:

        var bolt: Dictionary = bolts[i]
        var node: Node3D = bolt["node"]
        var velocity: Vector3 = bolt["vel"]

        var previous := node.global_position
        var next := previous + velocity * delta
        var life: float = float(bolt["life"]) - delta

        var remove := life <= 0.0

        if not remove and in_nebula and boss_alive:

            var boss_center := boss_root.global_position
            var closest := Geometry3D.get_closest_point_to_segment(boss_center, previous, next)

            if closest.distance_to(boss_center) < BOSS_RADIUS:

                _hit_boss(closest)
                remove = true

        # Pocisk gracza zestrzeliwuje naprowadzane kule Cyklopa

        if not remove:

            for k in range(boss_shots.size() - 1, -1, -1):

                var target_shot: Dictionary = boss_shots[k]

                if not bool(target_shot["homing"]):
                    continue

                var target_node: Node3D = target_shot["node"]
                var target_pos := target_node.global_position
                var near_point := Geometry3D.get_closest_point_to_segment(target_pos, previous, next)

                if near_point.distance_to(target_pos) < float(target_shot["hit_r"]) + 10.0:

                    _spawn_burst(target_pos, Color(0.9, 0.4, 1.0), 220.0, 0.6)

                    target_node.queue_free()
                    boss_shots.remove_at(k)

                    remove = true
                    break

        # Pocisk gracza trafia strażnika gwiazdy

        if not remove and in_nebula and orion_unlocked:

            for gi in range(orion_stars.size()):

                var guard_star: Dictionary = orion_stars[gi]

                if not bool(guard_star["g_alive"]):
                    continue

                var guard_node: Node3D = guard_star["g_node"]
                var guard_pos := guard_node.global_position
                var guard_near := Geometry3D.get_closest_point_to_segment(guard_pos, previous, next)

                if guard_near.distance_to(guard_pos) < float(guard_star["g_hit"]):

                    _hit_guardian(gi, guard_near)

                    remove = true
                    break

        if remove:

            node.queue_free()
            bolts.remove_at(i)

        else:

            node.global_position = next
            bolt["life"] = life

        i -= 1

    # Kule Cyklopa

    var ship := _ship_center()

    var pending_damage := 0.0

    var j := boss_shots.size() - 1

    while j >= 0:

        var shot: Dictionary = boss_shots[j]
        var shot_node: Node3D = shot["node"]
        var shot_velocity: Vector3 = shot["vel"]

        # Kule naprowadzające powoli skręcają w stronę statku

        if bool(shot["homing"]) and state == State.FLYING:

            var speed_now := shot_velocity.length()
            var want := ship - shot_node.global_position

            if speed_now > 1.0 and want.length() > 1.0:

                shot_velocity = shot_velocity.normalized().slerp(want.normalized(), clampf(1.2 * delta, 0.0, 1.0)) * speed_now
                shot["vel"] = shot_velocity

        var shot_previous := shot_node.global_position
        var shot_next := shot_previous + shot_velocity * delta
        var shot_life: float = float(shot["life"]) - delta

        var shot_remove := shot_life <= 0.0

        if not shot_remove and state == State.FLYING:

            var shot_closest := Geometry3D.get_closest_point_to_segment(ship, shot_previous, shot_next)

            if shot_closest.distance_to(ship) < float(shot["hit_r"]):

                pending_damage += float(shot["dmg"])
                shot_remove = true

        if shot_remove:

            shot_node.queue_free()
            boss_shots.remove_at(j)

        else:

            shot_node.global_position = shot_next
            shot["life"] = shot_life

        j -= 1

    if pending_damage > 0.0:
        _damage_ship(pending_damage)

    if not in_nebula:
        return

    # Odnawianie pancerza, gdy nikt nie strzela

    ship_hit_timer += delta

    if ship_hit_timer > 6.0 and ship_hp < SHIP_MAX_HP:
        ship_hp = minf(ship_hp + 4.0 * delta, SHIP_MAX_HP)

    if boss_alive:
        _update_boss(delta)

    _update_guardians(delta)


func _create_boss_ui() -> void:

    var canvas := CanvasLayer.new()
    canvas.name = "BossInterface"
    canvas.layer = 4

    add_child(canvas)

    boss_name_label = Label.new()

    boss_name_label.add_theme_font_size_override("font_size", 22)
    boss_name_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.55))
    boss_name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    boss_name_label.add_theme_constant_override("outline_size", 5)
    boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    boss_name_label.custom_minimum_size = Vector2(1100, 0)
    boss_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    boss_name_label.visible = false

    canvas.add_child(boss_name_label)

    boss_name_label.set_anchors_and_offsets_preset(
        Control.PRESET_CENTER_TOP,
        Control.PRESET_MODE_MINSIZE,
        12
    )

    boss_name_label.grow_horizontal = Control.GROW_DIRECTION_BOTH

    # Długi pasek życia bossa

    boss_bar = ProgressBar.new()

    boss_bar.min_value = 0.0
    boss_bar.max_value = BOSS_MAX_HP
    boss_bar.value = BOSS_MAX_HP
    boss_bar.show_percentage = false
    boss_bar.custom_minimum_size = Vector2(1100, 28)
    boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    boss_bar.visible = false

    var boss_fill := StyleBoxFlat.new()

    boss_fill.bg_color = Color(0.9, 0.12, 0.2)
    boss_fill.set_corner_radius_all(6)

    var boss_back := StyleBoxFlat.new()

    boss_back.bg_color = Color(0.1, 0.02, 0.05, 0.85)
    boss_back.border_color = Color(1.0, 0.4, 0.5)
    boss_back.set_border_width_all(2)
    boss_back.set_corner_radius_all(6)

    boss_bar.add_theme_stylebox_override("fill", boss_fill)
    boss_bar.add_theme_stylebox_override("background", boss_back)

    canvas.add_child(boss_bar)

    boss_bar.set_anchors_and_offsets_preset(
        Control.PRESET_CENTER_TOP,
        Control.PRESET_MODE_MINSIZE,
        46
    )

    boss_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH

    # Pancerz statku gracza (dół ekranu)

    ship_bar = ProgressBar.new()

    ship_bar.min_value = 0.0
    ship_bar.max_value = SHIP_MAX_HP
    ship_bar.value = SHIP_MAX_HP
    ship_bar.show_percentage = true
    ship_bar.custom_minimum_size = Vector2(420, 22)
    ship_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ship_bar.visible = false

    var ship_fill := StyleBoxFlat.new()

    ship_fill.bg_color = Color(0.2, 0.8, 1.0)
    ship_fill.set_corner_radius_all(5)

    var ship_back := StyleBoxFlat.new()

    ship_back.bg_color = Color(0.02, 0.06, 0.12, 0.85)
    ship_back.border_color = Color(0.3, 0.8, 1.0)
    ship_back.set_border_width_all(2)
    ship_back.set_corner_radius_all(5)

    ship_bar.add_theme_stylebox_override("fill", ship_fill)
    ship_bar.add_theme_stylebox_override("background", ship_back)

    canvas.add_child(ship_bar)

    ship_bar.set_anchors_and_offsets_preset(
        Control.PRESET_CENTER_BOTTOM,
        Control.PRESET_MODE_MINSIZE,
        70
    )

    ship_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH


func _update_boss_ui() -> void:

    var in_fight := in_nebula and has_blaster and state == State.FLYING

    var boss_visible := in_fight and boss_alive

    boss_bar.visible = boss_visible
    boss_name_label.visible = boss_visible
    ship_bar.visible = in_fight

    if boss_visible:

        boss_bar.value = boss_hp

        boss_name_label.text = (
            "CYKLOP MGŁAWICY   -   FAZA %d   -   %d / %d"
            % [boss_phase, int(boss_hp), int(BOSS_MAX_HP)]
        )

    if in_fight:
        ship_bar.value = ship_hp


# ============================================================
# GŁÓWNA PĘTLA
# ============================================================

func _process(delta: float) -> void:

    if menu_only or help_open:
        return

    play_time += delta
    autosave_timer += delta

    if autosave_timer >= AUTOSAVE_INTERVAL:

        autosave_timer = 0.0
        _save_progress()

    _update_bodies(delta)
    _update_world(delta)

    match state:

        State.IDLE:
            _update_camera()
            _update_prompt()
            _check_pickups(
                player.global_position + Vector3(0, 1.0, 0),
                PLAYER_SHARD_PICKUP,
                PLAYER_ORB_PICKUP
            )

        State.COUNTDOWN:
            _update_camera()
            _update_countdown(delta)

        State.LIFTOFF:
            _update_liftoff(delta)

        State.FLYING:
            _update_flight(delta)

        State.RETURNING:
            _update_return(delta)

        State.TALKING:
            _update_dialogue(delta)

        State.SHOP:
            pass

        State.WORKSHOP:
            pass

        State.TYMON:
            _update_tymon(delta)

        State.TELESCOPE:
            _update_telescope(delta)

        State.LANDING:
            _update_landing(delta)

        State.SURFACE:
            _update_surface(delta)

        State.WARP:
            _update_warp(delta)

    _mp_process(delta)
    _update_combat(delta)
    _update_ufo(delta)
    _update_environment_state()
    _update_hud(delta)


func _physics_process(delta: float) -> void:

    if menu_only or help_open:
        return

    _update_player(delta)


# ============================================================
# MULTIPLAYER (WebSocket, serwer przekazujący, maks. 5 graczy)
# Puste pole serwera w menu = gra solo (nic się nie zmienia).
# ============================================================

const MP_MAX_PLAYERS := 5
const MP_SEND_INTERVAL := 0.1
const MP_RETRY_INTERVAL := 3.0
const MP_CFG_PATH := "user://multiplayer.cfg"
const MP_LABEL_PIXEL := 0.0035

var mp_socket: WebSocketPeer
var mp_active := false
var mp_connected := false
var mp_full := false
var mp_my_id := 0
var mp_url := ""
var mp_name := ""
var mp_send_timer := 0.0
var mp_retry_timer := 0.0
var mp_remotes := {}
var mp_hud_label: Label
var mp_ui_url: LineEdit
var mp_ui_name: LineEdit


func _mp_load_cfg() -> Dictionary:

    var cfg := ConfigFile.new()
    var result := {"url": "", "name": ""}

    if cfg.load(MP_CFG_PATH) == OK:

        result["url"] = str(cfg.get_value("mp", "url", ""))
        result["name"] = str(cfg.get_value("mp", "name", ""))

    return result


func _mp_build_menu_fields(box: VBoxContainer) -> void:

    var saved := _mp_load_cfg()

    var title := Label.new()

    title.text = "MULTIPLAYER (do 5 graczy)  -  adres serwera wss://... (puste = gra solo)"
    title.add_theme_font_size_override("font_size", 15)
    title.add_theme_color_override("font_color", Color(0.6, 0.85, 1.0))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    box.add_child(title)

    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 12)
    row.alignment = BoxContainer.ALIGNMENT_CENTER

    box.add_child(row)

    mp_ui_url = LineEdit.new()
    mp_ui_url.custom_minimum_size = Vector2(560, 40)
    mp_ui_url.placeholder_text = "wss://twoj-serwer.onrender.com"
    mp_ui_url.text = str(saved["url"])

    row.add_child(mp_ui_url)

    mp_ui_name = LineEdit.new()
    mp_ui_name.custom_minimum_size = Vector2(220, 40)
    mp_ui_name.placeholder_text = "Twoja nazwa"
    mp_ui_name.max_length = 16
    mp_ui_name.text = str(saved["name"])

    row.add_child(mp_ui_name)


func _mp_store_menu_fields() -> void:

    if mp_ui_url == null or mp_ui_name == null:
        return

    var cfg := ConfigFile.new()

    cfg.set_value("mp", "url", mp_ui_url.text.strip_edges())
    cfg.set_value("mp", "name", mp_ui_name.text.strip_edges())
    cfg.save(MP_CFG_PATH)


func _mp_start() -> void:

    var saved := _mp_load_cfg()

    mp_url = str(saved["url"]).strip_edges()
    mp_name = str(saved["name"]).strip_edges()

    if mp_url == "":
        return

    if mp_name == "":
        mp_name = "Pilot" + str(randi() % 900 + 100)

    mp_active = true

    _mp_create_hud()
    _mp_connect()


func _mp_create_hud() -> void:

    var canvas := CanvasLayer.new()
    canvas.name = "MultiplayerHud"
    canvas.layer = 3

    add_child(canvas)

    mp_hud_label = Label.new()

    mp_hud_label.anchor_left = 1.0
    mp_hud_label.anchor_right = 1.0
    mp_hud_label.offset_left = -520.0
    mp_hud_label.offset_right = -14.0
    mp_hud_label.offset_top = 10.0
    mp_hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    mp_hud_label.add_theme_font_size_override("font_size", 16)
    mp_hud_label.add_theme_color_override("font_color", Color(0.7, 0.95, 1.0))
    mp_hud_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    mp_hud_label.add_theme_constant_override("outline_size", 5)
    mp_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

    canvas.add_child(mp_hud_label)


func _mp_connect() -> void:

    mp_socket = WebSocketPeer.new()
    mp_connected = false

    var err := mp_socket.connect_to_url(mp_url)

    if err != OK:

        mp_active = false

        if mp_hud_label != null:
            mp_hud_label.text = "MULTIPLAYER: zły adres serwera"


func _mp_send(data: Dictionary) -> void:

    if mp_socket == null:
        return

    if mp_socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
        return

    mp_socket.send_text(JSON.stringify(data))


func _mp_scope() -> String:

    if state == State.SURFACE:
        return "s" + str(landing_index)

    if in_nebula:
        return "n"

    return "w"


func _mp_is_flying() -> bool:

    return state == State.COUNTDOWN or state == State.LIFTOFF or state == State.FLYING \
        or state == State.RETURNING or state == State.WARP or state == State.LANDING


func _mp_send_state() -> void:

    var flying := _mp_is_flying()
    var pos: Vector3
    var quat := Quaternion.IDENTITY

    if flying:

        pos = rocket.global_position
        quat = rocket.global_basis.get_rotation_quaternion()

    else:

        pos = player.global_position
        quat = Quaternion(Vector3.UP, player.global_rotation.y)

    _mp_send({
        "t": "s",
        "p": [snappedf(pos.x, 0.01), snappedf(pos.y, 0.01), snappedf(pos.z, 0.01)],
        "q": [snappedf(quat.x, 0.001), snappedf(quat.y, 0.001), snappedf(quat.z, 0.001), snappedf(quat.w, 0.001)],
        "f": 1 if flying else 0,
        "sc": _mp_scope(),
        "sh": equipped
    })


func _mp_process(delta: float) -> void:

    if not mp_active or mp_socket == null:
        return

    mp_socket.poll()

    var sock_state := mp_socket.get_ready_state()

    if sock_state == WebSocketPeer.STATE_OPEN:

        if not mp_connected:

            mp_connected = true
            _mp_send({"t": "hello", "name": mp_name})

        while mp_socket.get_available_packet_count() > 0:
            _mp_handle(mp_socket.get_packet().get_string_from_utf8())

        mp_send_timer += delta

        if mp_send_timer >= MP_SEND_INTERVAL:

            mp_send_timer = 0.0
            _mp_send_state()

    elif sock_state == WebSocketPeer.STATE_CLOSED:

        mp_connected = false
        _mp_clear_remotes()

        if mp_full:
            mp_active = false
        else:

            mp_retry_timer += delta

            if mp_retry_timer >= MP_RETRY_INTERVAL:

                mp_retry_timer = 0.0
                _mp_connect()

    _mp_update_remotes(delta)
    _mp_update_hud()


func _mp_handle(text: String) -> void:

    var parsed: Variant = JSON.parse_string(text)

    if typeof(parsed) != TYPE_DICTIONARY:
        return

    var msg: Dictionary = parsed
    var kind := str(msg.get("t", ""))

    if kind == "welcome":

        mp_my_id = int(msg.get("id", 0))

        var list: Array = msg.get("players", [])

        for entry in list:

            if typeof(entry) == TYPE_DICTIONARY:
                _mp_add_remote(int(entry.get("id", 0)), str(entry.get("name", "Pilot")))

    elif kind == "join":

        _mp_add_remote(int(msg.get("id", 0)), str(msg.get("name", "Pilot")))

    elif kind == "leave":

        _mp_remove_remote(int(msg.get("id", 0)))

    elif kind == "full":

        mp_full = true

        if mp_hud_label != null:
            mp_hud_label.text = "MULTIPLAYER: serwer pełny (maks. %d graczy)" % MP_MAX_PLAYERS

    elif kind == "s":

        var id := int(msg.get("id", 0))

        if not mp_remotes.has(id):
            _mp_add_remote(id, "Pilot")

        var r: Dictionary = mp_remotes[id]
        var p: Array = msg.get("p", [0, 0, 0])
        var q: Array = msg.get("q", [0, 0, 0, 1])

        if p.size() < 3 or q.size() < 4:
            return

        var new_pos := Vector3(float(p[0]), float(p[1]), float(p[2]))
        var new_quat := Quaternion(float(q[0]), float(q[1]), float(q[2]), float(q[3]))

        if new_quat.length() < 0.5:
            new_quat = Quaternion.IDENTITY

        r["target"] = new_pos
        r["quat"] = new_quat.normalized()
        r["flying"] = int(msg.get("f", 0)) == 1
        r["scope"] = str(msg.get("sc", "w"))

        if not r["seen"]:

            r["seen"] = true
            r["root"].global_position = new_pos


func _mp_remote_color(id: int) -> Color:

    var colors := [
        Color(1.0, 0.45, 0.35), Color(0.4, 0.85, 1.0), Color(0.6, 1.0, 0.45),
        Color(1.0, 0.85, 0.3), Color(0.85, 0.5, 1.0), Color(1.0, 0.6, 0.85)
    ]

    return colors[id % colors.size()]


func _mp_add_remote(id: int, pname: String) -> void:

    if id <= 0 or id == mp_my_id:
        return

    if mp_remotes.has(id):

        mp_remotes[id]["name"] = pname
        mp_remotes[id]["label"].text = pname

        return

    var color := _mp_remote_color(id)

    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = true
    mat.emission = color
    mat.emission_energy_multiplier = 0.6

    var root := Node3D.new()
    root.name = "RemotePlayer" + str(id)
    root.visible = false

    add_child(root)

    # Model statku (lecący gracz)

    var ship := Node3D.new()

    root.add_child(ship)

    var body := CylinderMesh.new()
    body.top_radius = 0.85
    body.bottom_radius = 0.85
    body.height = 7.0

    var body_node := MeshInstance3D.new()
    body_node.mesh = body
    body_node.material_override = mat
    body_node.rotation.x = PI / 2.0

    ship.add_child(body_node)

    var nose := CylinderMesh.new()
    nose.top_radius = 0.0
    nose.bottom_radius = 0.85
    nose.height = 2.0

    var nose_node := MeshInstance3D.new()
    nose_node.mesh = nose
    nose_node.material_override = mat
    nose_node.rotation.x = PI / 2.0
    nose_node.position = Vector3(0, 0, -4.5)

    ship.add_child(nose_node)

    # Model pieszego gracza

    var walker := Node3D.new()

    root.add_child(walker)

    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.8

    var capsule_node := MeshInstance3D.new()
    capsule_node.mesh = capsule
    capsule_node.material_override = mat
    capsule_node.position.y = 0.9

    walker.add_child(capsule_node)

    var tag := Label3D.new()

    tag.text = pname
    tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    tag.fixed_size = true
    tag.pixel_size = MP_LABEL_PIXEL
    tag.no_depth_test = true
    tag.font_size = 32
    tag.outline_size = 8
    tag.modulate = color
    tag.position = Vector3(0, 3.0, 0)

    root.add_child(tag)

    mp_remotes[id] = {
        "root": root,
        "ship": ship,
        "walker": walker,
        "label": tag,
        "name": pname,
        "target": Vector3.ZERO,
        "quat": Quaternion.IDENTITY,
        "flying": false,
        "scope": "w",
        "seen": false
    }


func _mp_remove_remote(id: int) -> void:

    if not mp_remotes.has(id):
        return

    var r: Dictionary = mp_remotes[id]
    var root: Node3D = r["root"]

    root.queue_free()
    mp_remotes.erase(id)


func _mp_clear_remotes() -> void:

    for id in mp_remotes.keys():
        _mp_remove_remote(int(id))


func _mp_update_remotes(delta: float) -> void:

    var my_scope := _mp_scope()
    var cam := get_viewport().get_camera_3d()
    var blend := 1.0 - exp(-12.0 * delta)

    for id in mp_remotes.keys():

        var r: Dictionary = mp_remotes[id]
        var root: Node3D = r["root"]

        var same_scope: bool = r["seen"] and r["scope"] == my_scope

        root.visible = same_scope

        if not r["seen"]:
            continue

        var target: Vector3 = r["target"]

        if root.global_position.distance_to(target) > 5000.0:
            root.global_position = target
        else:
            root.global_position = root.global_position.lerp(target, blend)

        var flying: bool = r["flying"]
        var ship: Node3D = r["ship"]
        var walker: Node3D = r["walker"]

        ship.visible = flying
        walker.visible = not flying

        var current_quat := root.global_basis.get_rotation_quaternion()
        var new_quat: Quaternion = current_quat.slerp(r["quat"], blend)

        root.global_basis = Basis(new_quat)

        # Z daleka model rośnie, żeby inny gracz był widoczny w kosmosie

        var grow := 1.0

        if cam != null and same_scope:
            grow = maxf(1.0, cam.global_position.distance_to(root.global_position) * 0.006)

        root.scale = Vector3.ONE * grow


func _mp_update_hud() -> void:

    if mp_hud_label == null:
        return

    if mp_full:
        return

    if not mp_connected:

        mp_hud_label.text = "MULTIPLAYER: łączenie z serwerem..."

        return

    var names: Array[String] = [mp_name + " (Ty)"]

    for id in mp_remotes.keys():
        names.append(str(mp_remotes[id]["name"]))

    mp_hud_label.text = "ONLINE %d/%d:  %s" % [names.size(), MP_MAX_PLAYERS, ", ".join(names)]


func _exit_tree() -> void:

    if mp_socket != null:
        mp_socket.close()
