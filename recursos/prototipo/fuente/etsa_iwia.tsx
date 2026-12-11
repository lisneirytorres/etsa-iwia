import { useEffect, useRef, useGrokTheme } from "grok/canvas";

// =====================================================================
// ETSA Y EL DEMONIO IWIA — prototipo completo de referencia (para portar a Godot 4.3)
// Resolución nativa 320x180 (16:9), tiles 16x16, personajes 32x32.
// Todo se dibuja en un canvas de 320x180 y se escala con vecino más cercano.
// Escenas: title / select / info / cine / top (vista desde arriba) / side (Iwia lateral) / camp / credits
// =====================================================================

// Cantidad de enemigos de cada nivel (números enteros). Cambia un número y el nivel reparte esa cantidad
// entre sus grupos y emboscadas (proporcional al diseño). nivel4 es el mini jefe: 1 = solo el Emboscado de corteza.
const cantidad_enemigos = { nivel1: 12, nivel2: 14, nivel3: 12, nivel4: 1, nivel5: 16, nivel6: 12 };

type Sp = "guacamayo" | "mirlo" | "vencejo" | "ermitano" | "carpintero" | "halcon" | "eufonia" | "tucan" | "hoacin";
type BK = Sp | "paloma" | "garza" | "perico";
type EK = "sombra" | "murci" | "espinero" | "guardian" | "jaguar" | "lazo";
type Scene = "title" | "select" | "info" | "cine" | "top" | "side" | "camp" | "credits";
type Ov = "" | "dialog" | "codex" | "lvlup" | "pause" | "dead" | "aves";
interface Run { lvl: number; exp: number; hp: number; maxHp: number; cht: number; birds: Sp[]; party: Sp[]; pk: Record<string, number>; dmg: number; crit: number; pierce: number; poison: number; bleed: number; burn: number; ammoMax: number; dashMul: number; shield: number; birdDmg: number; time: number; revived: number; kills: number; seen: string[]; flags: string[]; dove: number }
interface Line { w: string; t: string; ch?: string[] }
interface Stage { id: string; n: string; k: string; reg: number; sp?: Sp[] }
interface Scn { sat: number; dark: number; birds: number; huts: number; fire: boolean; sky: number; ruin: boolean }
interface Shot { bg: string; s?: Scn; card?: string; dur?: number; L: Line[]; etsa?: number[]; dove?: number[]; iw?: number[]; walk?: boolean; beam?: boolean; lab?: string }
interface LC { w: number; h: number; seed: number; river: boolean; dark: number; mix: EK[]; n0: number; cap: number; rate: number; npc: string; n: number; mech?: string }
interface Ent { k: EK; x: number; y: number; kx: number; ky: number; hp: number; max: number; r: number; spd: number; st: string; t: number; cd: number; hc: number; fl: number; pois: number; bleed: number; burn: number; dot: number; stun: number; mark: number; ax: number; ay: number; dead: boolean; elite: boolean; oc: number; ph: number }
interface Proj { x: number; y: number; vx: number; vy: number; dmg: number; life: number; foe: boolean; pierce: number; hits: Ent[]; k: number }
interface Part { x: number; y: number; vx: number; vy: number; life: number; max: number; c: string; s: number; gr: number }
interface Flo { x: number; y: number; t: number; s: string; c: string }
interface Fea { x: number; y: number; sp: BK; done: boolean; prog: number; opt: boolean }
interface Npc { x: number; y: number; k: string; done: boolean }
interface Tel { x: number; y: number; r: number; t: number; max: number; a: number; len: number }
interface Can { x: number; y: number; v: number; palm: boolean; id: number }
interface Fol { sp: Sp; x: number; y: number; fl: number; cd: number; tg: Ent | null }
interface Fly { k: BK; x: number; y: number; vx: number; vy: number; t: number }
interface HelpRow { k: string; a: string; only?: string }
interface HelpSec { t: string; rows: HelpRow[] }
interface Btn { x: number; y: number; w: number; h: number; id: number }
interface Rock { x: number; y: number; vx: number; vy: number; r: number }
interface Ast { sp: BK; x: number; y: number; t: number; heal: boolean; sy: number }
interface IW { hp: number; max: number; ph: number; st: string; t: number; dur: number; atk: string; arm: number; arm2: number; lean: number; mouth: number; fl: number; stun: number; deadT: number; last: string; inv: number; rage: number; q: string[]; trans: number; hurt: number }

// Sprite de Etsa 23x32 (de /workspace/sprites/etsa): 0 quieto, 1-4 caminar lado, 5-8 caminar abajo
const EF: string[] = [
"........a.b............|......aabbcc...........|.....abbdadca..........|....bd.ebbe.dca........|...cd.eeeeeee.da.......|.....eebebebee.........|....dffffffffd.........|...dffgggggfffd........|..dffgghhhhhffd........|..dfhijdhhjdd..........|..dfhhkhdhkhd..........|..dihhhhhdlllllllllllld|..dmiiiiddnnnnnnnnnnnnd|...dmmidddhd...dhd.....|....ddkbd.di...did.....|....dnhhd.dd...dd......|...dinhhhd.............|..dmihhnhhd............|...ddhhhhnd............|....doooopd............|....dopopod............|....dpopopd............|....dopopod............|.....doood.............|......dhd.dhd..........|......dhd.dhd..........|......did.dmd..........|......did.dmd..........|.....diiddmmdd.........|.....dhhhdhhhd.........|......dhd.dhdd.........|.......dd..dd..........",
"........a.b............|......aabbcc...........|.....abbdadca..........|....bd.ebbe.dca........|...cd.eeeeeee.da.......|.....eebebebee.........|....dffffffffd.........|...dffgggggfffd........|..dffgghhhhhffd........|..dfhijdhhjdd..........|..dfhhkhdhkhd..........|..dihhhhhdlllllllllllld|..dmiiiiddnnnnnnnnnnnnd|...dmmidddhd...dhd.....|....ddkbd.di...did.....|....dnhhd.dd...dd......|...dinhhhd.............|..dmihhnhhd............|...ddhhhhnd............|....doooopd............|....dopopod............|....dpopopd............|....dopopod............|.....doood.............|....dhd....dhd.........|...dhd.....dhd.........|...dmd.....did.........|..dmd......did.........|.dmmdd.....diidd.......|.dhhhd.....dhhhd.......|..dhd.......dhdd.......|...dd........dd........",
".......................|.......a.b.............|.....aabbcc............|....abbdadca...........|...bd.ebbe.dca.........|..cd.eeeeeee.da........|.....eebebebee.........|....dffffffffd.........|...dffgggggfffd........|..dffgghhhhhffd........|..dfhijdhhjdd..........|..dfhhkhdhkhd..........|..dihhhhhdlllllllllllld|..dmiiiiddnnnnnnnnnnnnd|...dmmidddhd...dhd.....|....ddkbd.di...did.....|....dnhhd.dd...dd......|...dinhhhd.............|..dmihhnhhd............|...ddhhhhnd............|....doooopd............|....dopopod............|....dpopopd............|....dopopod............|.....ddhdddhd..........|......dhd.dhd..........|......did.dhd..........|......did.dhd..........|.....diid.dhhd.........|.....dhhhd..d..........|......dhdd.............|.......dd..............",
"........a.b............|......aabbcc...........|.....abbdadca..........|....bd.ebbe.dca........|...cd.eeeeeee.da.......|.....eebebebee.........|....dffffffffd.........|...dffgggggfffd........|..dffgghhhhhffd........|..dfhijdhhjdd..........|..dfhhkhdhkhd..........|..dihhhhhdlllllllllllld|..dmiiiiddnnnnnnnnnnnnd|...dmmidddhd...dhd.....|....ddkbd.di...did.....|....dnhhd.dd...dd......|...dinhhhd.............|..dmihhnhhd............|...ddhhhhnd............|....doooopd............|....dopopod............|....dpopopd............|....dopopod............|.....doood.............|....dhd....dhd.........|...dhd.....dhd.........|...did.....dmd.........|..did......dmd.........|.diidd.....dmmdd.......|.dhhhd.....dhhhd.......|..dhdd......dhd........|...dd........dd........",
".......................|.........a.b...........|.......aabbcc..........|......abbdadca.........|.....bd.ebbe.dca.......|....cd.eeeeeee.da......|.....eebebebee.........|....dffffffffd.........|...dffgggggfffd........|..dffgghhhhhffd........|..dfhijdhhjdd..........|..dfhhkhdhkhd..........|..dihhhhhdlllllllllllld|..dmiiiiddnnnnnnnnnnnnd|...dmmidddhd...dhd.....|....ddkbd.di...did.....|....dnhhd.dd...dd......|...dinhhhd.............|..dmihhnhhd............|...ddhhhhnd............|....doooopd............|....dopopod............|....dpopopd............|....dopopod............|.....ddhdd.dhd.........|......dhd..dhd.........|......dmd..did.........|......dmd..did.........|.....dmmd..diid........|.....dhhhd.dhd.........|......dhdd.............|.......dd..............",
".........a.b...........|.......aabbca..........|......abbdaadcb........|.....bdebbebbedca......|....cdeeeeeeeeeda......|.....eebebebebee.......|....dffffffffffd.......|...dffggggggggffd......|...dffghhhhhhgffd......|...dfhijdhhdjifd.......|...ddhkhdhhdhkhdd.dd...|...dmihhhhhhhhimd.ln...|....dmihhhhhhimd..ln...|.....ddkbkbkbdd...ln...|....dinhhjhhnhd..dln...|...dihhhhnhhnhhddhdn...|..dh.dhhnhhhnhdddhdn...|.dhn.dhhhhhhhhd.dnhd...|dhd..dooooooood..dhhd..|did.dpopopopopod.ddd...|.d..dopopopopopod.ln...|....dpopopopopopd.ln...|.....dooooooood...ln...|......dooood......dd...|.....dhd...dhd.........|....dhd....dhd.........|....dhd....dhd.........|...did.....did.........|..diid.....diid........|..dhhhd....dhhd........|..dhhd......dhd........|...dd.......dd.........",
".......................|..........a.b..........|........aabbca.........|.......abbdaadcb.......|......bdebbebbedca.....|.....cdeeeeeeeeeda.....|.....eebebebebee.......|....dffffffffffd.......|...dffggggggggffd......|...dffghhhhhhgffd......|...dfhijdhhdjifd.......|...ddhkhdhhdhkhdd.dd...|...dmihhhhhhhhimd.ln...|....dmihhhhhhimd..ln...|.....ddkbkbkbdd...ln...|....dinhhjhhnhd..dln...|...dihhhhnhhnhhddhdn...|...h.dhhnhhhnhdddhdn...|..dhndhhhhhhhhd.dnhd...|..dhddooooooood..dhhd..|..didpopopopopod.ddd...|...ddopopopopopod.ln...|....dpopopopopopd.ln...|.....dooooooood...ln...|......dhdoodhd....dd...|.....dhd...dhd.........|.....dhd...dhd.........|....did....did.........|....diid...diid........|....dhhd...dhhd........|...........dhd.........|...........dd..........",
".........a.b...........|.......aabbca..........|......abbdaadcb........|.....bdebbebbedca......|....cdeeeeeeeeeda......|.....eebebebebee.......|....dffffffffffd.......|...dffggggggggffd......|...dffghhhhhhgffd......|...dfhijdhhdjifd.......|...ddhkhdhhdhkhdd.dd...|...dmihhhhhhhhimd.ln...|....dmihhhhhhimd..ln...|.....ddkbkbkbdd...ln...|....dinhhjhhnhd..dln...|...dihhhhnhhnhhddhdn...|...hddhhnhhhnhdddhdn...|...dhnhhhhhhhhd.dnhd...|...dhdooooooood..dhhd..|....dpopopopopod.ddd...|....dopopopopopod.ln...|....dpopopopopopd.ln...|.....dooooooood...ln...|......dooood......dd...|......dhd...dhd........|......dhd....dhd.......|......dhd....dhd.......|......did.....did......|.....diid.....diid.....|.....dhhd....dhhhd.....|.....dhd......dhhd.....|......dd.......dd......",
".......................|........a.b............|......aabbca...........|.....abbdaadcb.........|....bdebbebbedca.......|...cdeeeeeeeeeda.......|.....eebebebebee.......|....dffffffffffd.......|...dffggggggggffd......|...dffghhhhhhgffd......|...dfhijdhhdjifd.......|...ddhkhdhhdhkhdd.dd...|...dmihhhhhhhhimd.ln...|....dmihhhhhhimd..ln...|.....ddkbkbkbdd...ln...|....dinhhjhhnhd..dln...|...dihhhhnhhnhhddhdn...|...h.dhhnhhhnhdddhdn...|..dhndhhhhhhhhd.dnhd...|..dhddooooooood..dhhd..|..didpopopopopod.ddd...|...ddopopopopopod.ln...|....dpopopopopopd.ln...|.....dooooooood...ln...|......dhdodhd.....dd...|......dhd..dhd.........|......dhd..dhd.........|......did..did.........|.....diid..diid........|.....dhhd..dhhd........|.....dhd...............|......dd..............."];
const DOVE = ["...............oooo.............|.......o......dwwwwdd...........|......dlo....owdddwwwd..........|.....ogd.....ogd..odwwo.........|......o.......dgd...dwo.........|............odlllddddwwo........|...........dllldlllldwwo........|..........olddd.oodlldwo........|.....o....ogd.....dwwlwo........|....dlo....dgoooooddwwwwo.......|...ogd......odwwwwwllwwwwo......|....o.......owdddlllwwwewwo.....|............ogddllwwwwwwwbbo....|...........oodlldwwwwwwwwdo.....|..........olllllyllwwwwwyyo.....|........oolllllyyllwwwwwyo......|.......ollmmmmmwyyywwwoyyo......|......ogmglllllmmcyyyyyco.......|......omdggllllllyycYcyyo.......|.....oomdgdggdggdcyYwYyco.......|....ommmddggdggdgwyYcYywo.......|...omgdgmgdgdgdgmwcYCYco........|....omdmdgmmmmmmwwwwYwwo........|.....omgmgmglllllwwwwwo.........|....olllgggllllpllloopo.........|....olldggllooopooo.opo.........|...olldggllo.opppo.opppo........|...olllgloo.okokokokokoko.......|...oldgglo...o.o.o.o.o.o........|...oldglo.......................|...ollglo.......................|...oldgo........................|....olggo.......................|....owlgoo......................|....oolgowo.....................|...owolwgoo.....................|....owlooowoo...................|.....oowo.owlo..................|.......olo.oo...................|........o.......................", "................ooo.............|...............dwwwdd...........|.......o......owddwwwd..........|......dlo.....ogd.odwwo.........|.....ogd......odgo..dwo.........|......o....oodlllddddwwo........|..........dlllldlllldwwo........|.....o...oldddd.oodlldwo........|....dlo..ogd......dwwlwo........|...ogd....dgo..oooddwwwwo.......|....o......o..dwwwwllwwwwo......|.............owddlllwwwewwo.....|.............dgdllwwwwwwwbbo....|...........odllldwwwwwwwwdo.....|.........oolllllyllwwwwwyyo.....|........ollllllyyllwwwwwyo......|.......olommmmmwyyywwwoyyo......|......oggmlllllmmcyyyyyco.......|......omdglllllllyycYcyyo.......|......omdgdggdggdcyYwYyco.......|.....ommddggdggdgwyYcYywo.......|....omdgdgdgdgdgmwcYCYco........|.....omgmgdmmmmmwwwwYwwo........|.....olmdmdmlllllwwwwwo.........|.....olldggglllplllooo..........|....olldggllooopooo.opo.........|....oldlgglo.opppo..opo.........|....ollgglo.okokokoopppo........|....oldggo...o.o.ookokoko.......|....oldglo.........o.o.o........|....ollgo.......................|....oldgo.......................|.....olggo......................|....owllgo......................|....ooolgwo.....................|...owoowlgo.....................|....oowloowooo..................|......owoooowlo.................|.......oolo.oo..................|.........o......................", "..............oooo..............|.......o.....dwwwwdd............|......dlo...owdddwwwd...........|.....ogd....ogd..oodwd..........|......o......dgdd...dwo.........|.............ddllddddwwo........|............dllddllldwwo........|.....o.....oldd..odlldwo........|....dlo....ogd....dwwlwo........|...ogd......dgddddddwwwwo.......|....o.......dwwwwwwllwwwwo......|...........owddddlllwwwewwo.....|...........ogdddllwwwwwwwbbo....|............dglllwwwwwwwwdo.....|...........ollllyllwwwwwyyo.....|..........ollllyyllwwwwwyo......|........oolmmmmwyyywwwoyyo......|.......olmgllllmmcyyyyyco.......|......ogdglglllllyycYcyyo.......|....ooomdgdggdggdcyYwYyco.......|...ommmmddggdggdgwyYcYywo.......|..omdgdmmgdgdgdgmwcYCYco........|...omgmgdmmmmmmmwwwwYwwo........|....omdmdmgglllllwwwwwo.........|....olllggglllllllloopo.........|...olldgggllooopooo.opo.........|...oldgggloo..opo..opppo........|..olllgglo...opppookokoko.......|..oldlglo...okokokoo.o.o........|..oldggo.....o.o.o..............|..ollglo........................|..oldglo........................|...olglo........................|...olwgo.o......................|....olgoowo.....................|...owlgwooo.....................|...owloo.owo....................|....ooowoowlo...................|......olo.oo....................|.......o........................"];
const DPAL: Record<string, string> = { o: "#4a4c58", w: "#ffffff", l: "#eaf0f6", g: "#c8d0da", d: "#9ea8b6", e: "#101018", b: "#c4b4aa", y: "#e8c860", c: "#a8e0f0", Y: "#b08830", C: "#6eb4d2", p: "#e8a496", k: "#5a4648", m: "#6c7486" };
const EPAL: Record<string, string> = { a: "#c42a24", b: "#e6ba20", c: "#2466b0", d: "#0e0a08", e: "#5c3818", f: "#1c140e", g: "#3a281a", h: "#a6603e", i: "#c47e5a", j: "#f0e6d6", k: "#b5201c", l: "#563822", m: "#72402a", n: "#2a1a10", o: "#882c1e", p: "#481c14" };

// 9 aves rescatables + la paloma Yápankam = 10. Especies reales (guiapuyo.com, Aves de la región amazónica); los dones son invento del juego.
const SPL: Sp[] = ["guacamayo", "mirlo", "vencejo", "ermitano", "carpintero", "halcon", "eufonia", "tucan", "hoacin"];
const AB: Record<Sp, { n: string; sci: string; a: string; d: string }> = {
  guacamayo: { n: "Guacamayo azul y amarillo", sci: "Ara ararauna", a: "Escudo de plumas", d: "Escudo de plumas: aguanta 3 golpes" },
  mirlo: { n: "Mirlo piconegro", sci: "Turdus ignobilis", a: "Defensa", d: "Defensa: recibes 25% menos daño" },
  vencejo: { n: "Vencejo de morete", sci: "Tachornis squamata", a: "Velocidad", d: "Te mueves 20% más rápido" },
  ermitano: { n: "Ermitaño piquigrande", sci: "Phaethornis malaris", a: "Dash", d: "Dash desbloqueado: Espacio o Shift" },
  carpintero: { n: "Carpintero crestirrojo", sci: "Campephilus melanoleucos", a: "Velocidad de ataque", d: "Atacas más rápido" },
  halcon: { n: "Halcón cazamurciélagos", sci: "Falco rufigularis", a: "Ave cazadora", d: "Vuela contigo y ataca sola" },
  eufonia: { n: "Eufonia ventrinaranja", sci: "Euphonia xanthogaster", a: "Frutos que curan", d: "Te cura con frutos si te hieren" },
  tucan: { n: "Tucán goliblanco", sci: "Ramphastos tucanus", a: "Ataque", d: "Ataque: tu daño sube 25%" },
  hoacin: { n: "Hoacín", sci: "Opisthocomus hoazin", a: "Olor que frena", d: "Su olor frena enemigos; vas ágil" },
};
const STAGES: Stage[] = [
  { id: "c1", n: "Pesadilla (cinemática)", k: "cine", reg: 0 },
  { id: "tut", n: "Tutorial", k: "tut", reg: 0 },
  { id: "c3", n: "La verdad (cinemática)", k: "cine", reg: 0 },
  { id: "b1", n: "Amazonía Baja · Nivel 1", k: "lvl", reg: 0, sp: ["mirlo", "guacamayo"] },
  { id: "b2", n: "Amazonía Baja · Nivel 2", k: "lvl", reg: 0, sp: ["ermitano", "vencejo"] },
  { id: "b3", n: "Amazonía Baja · Nivel 3", k: "lvl", reg: 0, sp: ["carpintero"] },
  { id: "mini", n: "Nivel 4 · Mini jefe: Emboscado de corteza", k: "mini", reg: 0, sp: ["halcon", "eufonia"] },
  { id: "r1", n: "Reflexión con las aves (cinemática)", k: "cine", reg: 0 },
  { id: "a1", n: "Amazonía Alta · Nivel 5", k: "lvl", reg: 1, sp: ["tucan", "hoacin"] },
  { id: "a2", n: "Amazonía Alta · Nivel 6 (meganivel)", k: "lvl", reg: 1 },
  { id: "c5", n: "Encuentro con Iwia (cinemática)", k: "cine", reg: 1 },
  { id: "boss", n: "Pelea con Iwia", k: "boss", reg: 1 },
  { id: "end", n: "Final y créditos", k: "cine", reg: 1 },
];
const LCF: Record<string, LC> = {
  tut: { w: 26, h: 11, seed: 3, river: false, dark: 0, mix: [], n0: 0, cap: 0, rate: 0, npc: "", n: 0 },
  b1: { w: 64, h: 15, seed: 11, river: false, dark: 0, mix: ["sombra", "sombra", "murci"], n0: 3, cap: 4, rate: 6, npc: "", n: 2, mech: "rio" },
  b2: { w: 42, h: 24, seed: 23, river: false, dark: 0.56, mix: ["sombra", "murci", "murci", "espinero"], n0: 5, cap: 7, rate: 3.4, npc: "garza", n: 2, mech: "cueva" },
  b3: { w: 22, h: 46, seed: 37, river: false, dark: 0.12, mix: ["sombra", "murci", "espinero", "sombra"], n0: 4, cap: 7, rate: 3, npc: "", n: 2, mech: "ceibo" },
  mini: { w: 24, h: 15, seed: 41, river: false, dark: 0.3, mix: [], n0: 0, cap: 0, rate: 0, npc: "", n: 0 },
  a1: { w: 60, h: 18, seed: 53, river: false, dark: 0.18, mix: ["sombra", "murci", "espinero", "guardian"], n0: 7, cap: 9, rate: 3, npc: "", n: 2, mech: "pantano" },
  a2: { w: 64, h: 15, seed: 67, river: false, dark: 0.22, mix: ["murci", "espinero", "guardian", "sombra"], n0: 7, cap: 10, rate: 2.6, npc: "altar", n: 2, mech: "trampas" },
  a3: { w: 36, h: 58, seed: 79, river: false, dark: 0.12, mix: ["guardian", "espinero", "murci", "sombra", "guardian"], n0: 8, cap: 10, rate: 2.4, npc: "", n: 3, mech: "cascada" },
};
// niveles nuevos (ronda 9 dic): sin aparición continua; cada nivel coloca exactamente cantidad_enemigos (ver NL)
Object.assign(LCF, {
  b1: { w: 70, h: 16, seed: 11, river: false, dark: 0, mix: ["sombra", "murci"], n0: 0, cap: 0, rate: 0, npc: "", n: 2, mech: "puente" },
  b2: { w: 56, h: 32, seed: 23, river: false, dark: 0, mix: ["sombra", "murci", "espinero"], n0: 0, cap: 0, rate: 0, npc: "", n: 2, mech: "dash" },
  b3: { w: 46, h: 24, seed: 37, river: false, dark: 0.1, mix: ["sombra", "murci", "espinero"], n0: 0, cap: 0, rate: 0, npc: "", n: 1, mech: "embosc" },
  mini: { w: 28, h: 20, seed: 41, river: false, dark: 0.2, mix: ["sombra"], n0: 0, cap: 0, rate: 0, npc: "", n: 0, mech: "corteza" },
  a1: { w: 66, h: 18, seed: 53, river: false, dark: 0.15, mix: ["sombra", "espinero", "guardian"], n0: 0, cap: 0, rate: 0, npc: "", n: 2, mech: "derrumbe" },
  a2: { w: 44, h: 44, seed: 67, river: false, dark: 0.18, mix: ["sombra", "espinero", "guardian"], n0: 0, cap: 0, rate: 0, npc: "", n: 0, mech: "mega" },
});
// los monstruitos "lazo" ya no aparecen en los niveles nuevos
const LZ: Record<string, number> = {};
// plumas quitadas por nivel en la ronda de recortes: su EXP y su aporte a «revived» se acreditan con la última pluma obligatoria
const CUTF: Record<string, number> = { b1: 1, b2: 1, b3: 1, a1: 1, a2: 1, a3: 1 };
// ---------- niveles nuevos (boceto de Luis, 9 dic) ----------
// Mapas de texto: # árbol, r roca, . pasto, - sendero, ~ agua (te caes; se cruza con dash), = puente, b matorral, , flores,
// p palma de chonta, o isla, ^ espinas del suelo (hieren), L tronco bajo (se salta con dash), X tierra (muro), w pared de espinas,
// W cascada, T árbol que el mini jefe puede romper. Marcas: S inicio, 1-2 plumas, E salida, C cofre, G garza, A altar, J jaula, K mini jefe.
// g = grupos que ya esperan [x0, y0, x1, y1] con peso w; a = emboscadas (gates se cierran; waves = pesos de cada oleada).
// La cantidad real de cada grupo/oleada sale de repartir cantidad_enemigos.nivelN según los pesos (resto mayor).
interface NLG { n: string; o: number; r: number[]; w: number; mix: EK[] }
interface NLA { n: string; o: number; r: number[]; gates: number[][]; waves: number[]; mix: EK[]; pre?: boolean; slide?: boolean; boss?: boolean; zone?: number; open?: number[][] }
interface NLD { key: keyof typeof cantidad_enemigos; map: string[]; g: NLG[]; a: NLA[]; intro: string; tk: string; tt: string; hint?: number[][] }
const NL: Record<string, NLD> = {
  b1: {
    key: "nivel1", map: [
      "######################################################################",
      "######################################################################",
      "#########################################~~~~#########################",
      "##.#.#..#.###############################~~~~.............bbbbbbbbb.##",
      "##,......#.b.~~~....b#w..........w#.....#~~~~...#.....2......,......##",
      "##......,....~~~...b.#............#......~~~~.,.......-.............##",
      "##...................#............#....#.~~~~.........-#..........#.##",
      "##.----------------------------------1---====-----------------------##",
      "##.S-------------------------------------====----------------------E##",
      "##...................#............#......~~~~...............,.......##",
      "##.,p................#............#......~~~~....................#..##",
      "##..........~~~......#............#......~~~~...,#p#........#.......##",
      "##.#...#....~~~......#w..........w#......~~~~..............,........##",
      "#########################################~~~~#########################",
      "######################################################################",
      "######################################################################",
    ],
    g: [{ n: "Parte 1, camino de entrada", o: 1, r: [11, 4, 20, 12], w: 3, mix: ["sombra"] }, { n: "Parte 2, tras el puente", o: 3, r: [47, 3, 65, 12], w: 4, mix: ["sombra", "murci", "sombra"] }],
    a: [{ n: "Emboscada (sala cerrada)", o: 2, r: [23, 5, 32, 11], gates: [[21, 7, 21, 8], [34, 7, 34, 8]], waves: [5], mix: ["sombra", "sombra", "murci"] }],
    intro: "Nivel 1 — revive 2 aves y cruza el río por el puente", tk: "Ojo: más adelante hay una emboscada. Si las espinas cierran la sala, vence a todos para salir.", tt: "Ojo: más adelante hay una emboscada. Si las espinas cierran la sala, vence a todos para salir.",
  },
  b2: {
    key: "nivel2", map: [
      "########################################################",
      "########################################################",
      "##########################~~~~################~~~~~~~~##",
      "##..bbbbbbbbbbbbbbbbb.....~~~~oooooorrrrrooooo~~~~~~~~##",
      "##........................~~~~oooooorooorooooo~~~~~~~~##",
      "##........p.....,..b......~~~~ooooooo#Cooooooo~~~~~~~~##",
      "##.........................~~ooooooooooooooooo~~~~~~~~##",
      "##.-----------------------.~~ooooooooooooooooo~~~~~~~~##",
      "##.S------------------1---.~~oooooooooooooo2oo~~~~~~~~##",
      "##.....,......b..,.,.......~~ooooooooooooooooo~~~~~~~~##",
      "##..........b..............~~oooooooooo#oooooo~~~~~~~~##",
      "##....G...................~~~~~~~~~~ooo~~~~~~~~~~~~~~~##",
      "##........................~~~~~~~~~~~~~~~~~~~~~~~~~~~~##",
      "##..bbbbbbbbbbbbbbbbb.....~~~~~~~~~~~~~~~~~~~~~~~~~~~~##",
      "##########################~~~~~~~~~~...~~~~~~~~~~~~~~~##",
      "##########################~~~~w.....................w###",
      "##########################~~~~.......................###",
      "##########################~~~~.#.....................###",
      "##########################~~~~.......................###",
      "##########################~~~~.#...#.................###",
      "##########################~~~~.......................###",
      "##########################~~~~.......................###",
      "##########################~~~~.......................###",
      "##########################~~~~...#.....#..........#..###",
      "##########################~~~~.......................###",
      "##########################~~~~.......................###",
      "##########################~~~~w.....................w###",
      "##########################~~~~##########---#############",
      "##########################~~~~#######.........##########",
      "##########################~~~~#######bb..E..bb##########",
      "########################################################",
      "########################################################",
    ],
    g: [{ n: "Claro de inicio", o: 1, r: [7, 4, 19, 12], w: 5, mix: ["sombra", "murci", "sombra"] }, { n: "Isla del cofre", o: 2, r: [31, 5, 44, 10], w: 2, mix: ["espinero", "sombra"] }],
    a: [{ n: "Emboscada de abajo", o: 3, r: [31, 16, 51, 25], gates: [[36, 14, 38, 14], [40, 27, 42, 27]], waves: [7], mix: ["sombra", "murci", "espinero", "sombra"] }],
    intro: "Nivel 2 — revive al ermitaño: te da el dash para cruzar el agua", tk: "Sin puente: cruza el agua por el estrecho con dash (Espacio o Shift).", tt: "Sin puente: cruza el agua por el estrecho tocando Dash.",
    hint: [[25.6, 7.5, 0], [37, 10.7, 1]],
  },
  b3: {
    key: "nivel3", map: [
      "##############################################",
      "##############################################",
      "###w#....#####################################",
      "###w#.E-.#####bbbbbbbbbbbbbbbbbbbbb###########",
      "###w#.--.####bbbbbbbbbbbbbbbbbbbbbbb#######w##",
      "###w#.--.###w.......................w######w##",
      "###w#.--...-.........................######w##",
      "###w#......-.........................######w##",
      "###w#......-.....#...LLL.......#.....#.....w##",
      "###w########.........................#.....w##",
      "###w########...L..................L..----..w##",
      "###w########...L........1.........L..----..w##",
      "###w########...L..................L..----..w##",
      "###w########.........................#.....w##",
      "###w########.....#.......LLL...#.....#.....w##",
      "###w########.........................#...p.w##",
      "###w########.........................#...,.w##",
      "###w########w.......................w#.....w##",
      "###w#########bbbbbbbbbbbbbbbbbbbbbbb##.,...w##",
      "###w##########bbbbbbbbbbbbbbbbbbbbb###.,S..w##",
      "###w##################################.....w##",
      "##############################################",
      "##############################################",
      "##############################################",
    ],
    g: [],
    a: [{ n: "Gran emboscada", o: 1, r: [13, 5, 35, 17], gates: [[37, 10, 37, 12], [11, 6, 11, 8]], waves: [5, 7], mix: ["sombra", "murci", "espinero", "sombra"] }],
    intro: "Nivel 3 — la gran emboscada: dos oleadas", tk: "Revive al carpintero en plena emboscada: atacarás más rápido. Salta los troncos con dash.", tt: "Revive al carpintero en plena emboscada: atacarás más rápido. Salta los troncos con Dash.",
  },
  mini: {
    key: "nivel4", map: [
      "############################",
      "############################",
      "############################",
      "###.....,..............,.###",
      "###.,.E.............J....###",
      "###......................###",
      "###wwwwwwww......wwwwwwww###",
      "###......................###",
      "###......................###",
      "###..........K...........###",
      "###...T.............T....###",
      "###..........T...........###",
      "###......................###",
      "###......T.......T.......###",
      "###......................###",
      "###..T.......S........T..###",
      "###......................###",
      "############################",
      "############################",
      "############################",
    ],
    g: [],
    a: [{ n: "Arena del mini jefe", o: 1, r: [3, 7, 24, 16], gates: [[11, 6, 16, 6]], waves: [], mix: ["sombra"], boss: true }],
    intro: "", tk: "", tt: "",
  },
  a1: {
    key: "nivel5", map: [
      "##################################################################",
      "##################################################################",
      "##################################################################",
      "##.......^^..#...............#...........#...............#...#..##",
      "##.......^^..#...............#.....1..^^.#............r..#..2...##",
      "##.......^^..#...............##.^^....^^.#...............#^^....##",
      "##.......^^..#...............#..^^.......#.r....r........#^^....##",
      "##.......^^..#..........r....#..^^.......#...............#..#...##",
      "##.S-----^^-----------------------------------------------------##",
      "##.------^^----------------------------------------------------E##",
      "##.......^^..#...............#...#..^^^..#...............#......##",
      "##.......^^..#............r..#.....#^^^..#......r........#..^^..##",
      "##...........#........r...r..#.^^........#...............#..^^..##",
      "##....#.#....#...............#.^^........#...............#.A....##",
      "##.......^^..#...............#....#......#...............#......##",
      "##################################################################",
      "##################################################################",
      "##################################################################",
    ],
    g: [{ n: "Camino central entre espinas", o: 2, r: [30, 3, 40, 14], w: 4, mix: ["espinero", "sombra", "guardian", "sombra"] }],
    a: [{ n: "Derrumbe 1", o: 1, r: [15, 4, 27, 13], gates: [[13, 8, 13, 9], [29, 8, 29, 9]], waves: [6], mix: ["sombra", "espinero", "murci", "sombra"], slide: true },
        { n: "Derrumbe 2", o: 3, r: [43, 4, 55, 13], gates: [[41, 8, 41, 9], [57, 8, 57, 9]], waves: [6], mix: ["sombra", "espinero", "guardian", "murci"], slide: true }],
    intro: "Nivel 5 — derrumbes y espinas", tk: "Las espinas del suelo hieren: rodéalas o crúzalas con dash. Al vencer la oleada, se deshace la tierra del derrumbe.", tt: "Las espinas del suelo hieren: rodéalas o crúzalas con Dash. Al vencer la oleada, se deshace la tierra del derrumbe.",
  },
  a2: {
    key: "nivel6", map: [
      "############################################",
      "############################################",
      "##XX.............WWWWWWWWWW.............XX##",
      "##XXX............~~~~.E~~~~............XXX##",
      "##.XXX........................#.......XXX.##",
      "##..XXX..............................XXX..##",
      "##...XXX............................XXX...##",
      "##....XXX..........................XXX....##",
      "##.....XXX..............^^........XXX.....##",
      "##......XXX.............^^.......XXX......##",
      "##.......XXX.......#............XXX.......##",
      "##........XXX..................XXX........##",
      "##.........XXX................XXX.........##",
      "##..........XXX..............XXX..........##",
      "##...........XXX........#...XXX...........##",
      "##...r^^......XXX..........XXX.r.......r..##",
      "##....^^.......XXX........XXX.............##",
      "##..............XXX......XXX..............##",
      "##...............XXX....XXX...............##",
      "##................XXX..XXX................##",
      "##........r........XXXXXX.................##",
      "##.S................XXXX............r.....##",
      "##..................XXXX..................##",
      "##.................XXXXXX.................##",
      "##................XXX..XXX.........^^.....##",
      "##...........r...XXX....XXX........^^.....##",
      "##........r.....XXX......XXX...r..........##",
      "##.............XXX........XXX.............##",
      "##............XXX..........XXX............##",
      "##...........XXX............XXX...........##",
      "##..........XXX......#.......XXX..........##",
      "##.........XXX................XXX.........##",
      "##........XXX#.................XXX........##",
      "##.......XXX........#...........XXX.......##",
      "##......XXX...^^.................XXX......##",
      "##.....XXX....^^..................XXX.....##",
      "##....XXX..................^^......XXX....##",
      "##...XXX...................^^.......XXX...##",
      "##..XXX..............................XXX..##",
      "##.XXX.....................#..........XXX.##",
      "##XXX..................................XXX##",
      "##XX....................................XX##",
      "############################################",
      "############################################",
    ],
    g: [],
    a: [{ n: "Subregión oeste", o: 1, r: [3, 4, 19, 39], gates: [], waves: [3], mix: ["sombra", "espinero", "sombra"], pre: true, zone: 0, open: [[12.5, 30.5, 2.6]] },
        { n: "Subregión sur", o: 2, r: [4, 24, 39, 41], gates: [], waves: [3], mix: ["sombra", "espinero", "guardian"], pre: true, zone: 1, open: [[30.5, 30.5, 2.6]] },
        { n: "Subregión este", o: 3, r: [24, 4, 41, 39], gates: [], waves: [3], mix: ["espinero", "guardian", "sombra"], pre: true, zone: 2, open: [[30.5, 12.5, 2.6]] },
        { n: "Subregión norte", o: 4, r: [4, 2, 39, 19], gates: [], waves: [3], mix: ["guardian", "espinero", "sombra", "espinero"], pre: true, zone: 3 }],
    intro: "Nivel 6 — meganivel: despeja las 4 subregiones", tk: "Cada subregión despejada abre la tierra hacia la siguiente. Si te pegas al muro, los espineros vecinos te disparan.", tt: "Cada subregión despejada abre la tierra hacia la siguiente. Si te pegas al muro, los espineros vecinos te disparan.",
  },
};
// mapas por zonas de los niveles 4.1–4.6 (en tiles de 16 px; ya no se usan). r = salas [x, y, radio]; k = caminos [sala a, sala b, ancho];
// sc = atajo [x0, y0, x1, y1, puerta x0, y0, x1, y1, palanca x, y] que se abre desde el lado lejano; ar = sala-arena que se cierra hasta vencer a todos;
// f = salas con pluma; ex = salida; npc = sala del personaje; sec = objetivo extra [tipo, sala]; zn = nombres de zona que aparecen al llegar
interface LVD { sc?: number[]; ar: number; w: number; h: number; m: string; r: number[][]; k: number[][]; f: number[]; ex: number; npc?: number; sec: [string, number]; rv?: number[][]; cg?: number[]; hz?: number[]; zn: Record<number, string>; tk: string; tt: string }
const LV: Record<string, LVD> = {
  b1: {
    sc: [34, 11, 49, 12, 37, 11, 41, 12, 47, 12], ar: 6, w: 60, h: 15, m: "rio", r: [[5, 7, 3], [12, 10, 2], [16, 7, 2], [25, 6, 2], [29, 10, 3], [29, 3, 1.5], [33, 8, 3], [44, 8, 2], [50, 4, 3], [53, 11, 3]],
    k: [[0, 1, 3], [1, 2, 3], [2, 3, 3], [3, 4, 3], [4, 5, 1], [4, 6, 3], [6, 7, 3], [7, 8, 3], [8, 9, 3]], f: [4, 8], ex: 9, sec: ["cofre", 5], rv: [[19, 22], [37, 41]],
    zn: { 0: "Claro de la orilla", 2: "Río crecido", 4: "Pozas del claro", 7: "Segundo brazo del río", 8: "Escondite de las plumas", 9: "Salida" },
    tk: "Río crecido: cruza saltando de tronco en tronco. Si caes, vuelves a la orilla.",
    tt: "Río crecido: pasa de tronco en tronco con el joystick. Si caes, vuelves a la orilla.",
  },
  b2: {
    sc: [19, 4, 29, 5, 20, 4, 20, 5, 28, 4], ar: 2, w: 42, h: 24, m: "cueva", r: [[4, 20, 3], [12, 19, 2], [12, 12, 3], [5, 5, 3], [16, 5, 2], [22, 11, 3], [33, 4, 3], [30, 13, 2], [24, 20, 2], [36, 19, 3]],
    k: [[0, 1, 3], [1, 2, 3], [2, 3, 3], [3, 4, 2], [4, 5, 3], [5, 6, 2], [6, 7, 3], [7, 9, 2], [1, 8, 1]], f: [3, 6], ex: 9, npc: 5, sec: ["jaula", 8],
    zn: { 0: "Boca de la cueva", 2: "Tragaluz", 3: "Sala de las estalactitas", 5: "Poza de la garza", 6: "Raíces colgantes", 8: "Jaula escondida", 9: "Salida de la cueva" },
    tk: "Cueva: sigue las esporas luminosas hasta cada pluma. Si ves una sombra en el suelo, ¡sal de ahí!",
    tt: "Cueva: sigue las esporas luminosas hasta cada pluma. Si ves una sombra en el suelo, ¡sal de ahí!",
  },
  b3: {
    sc: [4, 11, 5, 24, 4, 16, 5, 17, 5, 12], ar: 4, w: 22, h: 46, m: "ceibo", r: [[11, 42, 3], [11, 36, 2], [4, 33, 2.5], [5, 26, 2], [11, 24, 3], [18, 20, 2.5], [16, 14, 2], [10, 12, 2], [4, 8, 2.5], [18, 39, 1.5]],
    k: [[0, 1, 3], [1, 2, 3], [2, 3, 3], [3, 4, 3], [4, 5, 3], [5, 6, 3], [6, 7, 3], [7, 8, 3], [1, 9, 1]], f: [2, 5], ex: 8, sec: ["cofre", 9],
    zn: { 0: "Raíces del ceibo", 2: "Rama baja", 4: "Tronco", 5: "Nido de epífitas", 8: "Copa del ceibo" },
    tk: "Ceibo gigante: sube por las ramas. ¡No pises el vacío!",
    tt: "Ceibo gigante: sube por las ramas. ¡No pises el vacío!",
  },
  a1: {
    ar: 3, w: 60, h: 18, m: "pantano", r: [[4, 9, 3], [13, 4, 2.2], [20, 13, 3], [28, 6, 3], [35, 12, 3], [30, 15, 1.4], [43, 5, 2.2], [50, 13, 3]],
    k: [[0, 1, 3], [1, 2, 3], [2, 3, 3], [3, 4, 3], [4, 6, 3], [6, 7, 3], [4, 5, 2]], f: [2, 4], ex: 7, sec: ["jaula", 5], hz: [1, 2, 3, 4, 6, 7],
    zn: { 0: "Orilla del pantano", 1: "Isla del hoacín", 2: "Isla de los juncos", 4: "Isla hundida", 7: "Salida del pantano" },
    tk: "Pantano: el lodo te frena. En las islas, el hoacín frena a los enemigos.",
    tt: "Pantano: el lodo te frena. En las islas, el hoacín frena a los enemigos.",
  },
  a2: {
    sc: [45, 3, 54, 4, 46, 3, 46, 4, 52, 4], ar: 4, w: 64, h: 15, m: "trampas", r: [[4, 7, 3], [14, 7, 2.5], [22, 3, 2.2], [24, 11, 2.2], [33, 7, 3], [42, 3, 2.2], [44, 11, 2.5], [36, 12, 1.4], [52, 7, 2.5], [57, 3, 2.2]],
    k: [[0, 1, 3], [1, 2, 3], [1, 3, 3], [2, 4, 3], [3, 4, 3], [4, 5, 3], [4, 6, 3], [5, 8, 3], [6, 8, 3], [8, 9, 3], [4, 7, 1]], f: [2, 6], ex: 9, npc: 4, sec: ["cofre", 7], cg: [1, 3, 5, 8],
    zn: { 0: "Entrada de piedra", 1: "Patio de las jaulas", 4: "Lugar de los ancestros", 6: "Sala hundida", 9: "Salida: escondite de Iwia" },
    tk: "Trampas: no te quedes quieto en las losas grises ni en las jaulas.",
    tt: "Trampas: no te quedes quieto en las losas grises ni en las jaulas.",
  },
  a3: {
    ar: 3, w: 36, h: 58, m: "cascada", r: [[7, 53, 3], [22, 52, 2.5], [10, 37, 3], [7, 30, 3], [9, 22, 2.5], [4, 17, 1.5], [31, 22, 2.5], [31, 15, 2.5], [29, 9, 2.5], [21, 8, 2.5], [12, 8, 2]],
    k: [[0, 1, 3], [2, 3, 3], [3, 4, 3], [4, 5, 1], [4, 6, 2], [6, 7, 3], [7, 8, 3], [8, 9, 3], [9, 10, 3]], f: [1, 4, 7], ex: 10, sec: ["jaula", 5],
    zn: { 0: "Remanso de la orilla", 1: "Banco de arena", 2: "Pie de la cascada", 3: "Cornisa mojada", 4: "Tras la cortina", 6: "Cara oculta de la cascada", 7: "Cornisa alta", 9: "Borde del río", 10: "Cima de la cascada" },
    tk: "Gran cascada: cruza el remanso por las piedras, sube por las cornisas y pasa tras la cortina de agua. ¡Cuidado con las rocas que arrastra!",
    tt: "Gran cascada: cruza el remanso por las piedras, sube por las cornisas y pasa tras la cortina de agua. ¡Cuidado con las rocas que arrastra!",
  },
};
for (const k of ["b1", "b2", "b3", "a1", "a2", "a3"]) delete LV[k];
const CODEX: Record<string, { t: string; d: string; g: string }> = {
  corteza: { t: "Emboscado de corteza (invento del juego)", d: "Invento del equipo: este mini jefe no sale en la leyenda de Etsa. Es un camaleón hecho de corteza y lianas, creado para el juego.", g: "En el juego: se camufla, lanza astillas y embiste. Escóndete tras los árboles: si choca con uno, lo rompe y queda aturdido." },
  cueva: { t: "El claro de rocas (invento del juego)", d: "Invento del equipo: este rincón de rocas no sale en la leyenda de Etsa. En la selva amazónica, los claros rodeados de piedras sirven de refugio natural.", g: "En el juego: en el nivel 2, el cofre de la isla está rodeado de rocas." },
  cascada: { t: "La gran cascada (invento del juego)", d: "Invento del equipo: esta cascada no sale en la leyenda de Etsa. Dato real (verifícalo con fuentes shuar): las cascadas son lugares sagrados ligados a Arútam; aquí solo son un obstáculo y no se muestra ningún ritual.", g: "En el juego: en el nivel 6 (meganivel), la salida hacia Iwia está junto a una cascada." },
  tantar: { t: "Tantar (escudo)", d: "Escudo shuar. Se usaba para protegerse durante la guerra y también con fines ceremoniales en los ritos.", g: "En el juego: mantén clic derecho o K para bloquear. Si lo levantas justo a tiempo, devuelves las espinas." },
  nanki: { t: "Nanki (lanza)", d: "Arma de guerra y de caza elaborada con chonta. En algunos casos se adorna con plumas de loro.", g: "En el juego: arma cuerpo a cuerpo (Q para cambiar). Empuja a los enemigos y puede causar sangrado." },
  flechas: { t: "Flechas y dardos envenenados", d: "Armas de madera usadas para la caza. Se envenenaban con anticipación y se secaban al fuego.", g: "En el juego: tus dardos envenenan y hacen daño cada medio segundo (el número verde)." },
  chonta: { t: "Chonta y chontaduro", d: "La chonta es una palmera. Su fruto rojizo, el chontaduro, es muy nutritivo y un alimento principal de los pueblos de la Amazonía.", g: "En el juego: pulsa Z para comer y curarte, o guárdalo para el campamento." },
  tzantza: { t: "Tzantza", d: "La tzantza (cabeza reducida) es una tradición ancestral shuar de gran simbolismo, ligada a los enfrentamientos entre grupos. Se recuerda con respeto como parte de la historia de este pueblo.", g: "En el juego no aparece como objeto, trofeo ni recompensa. Solo se menciona aquí." },
  paloma: { t: "Yápankam, la paloma", d: "En la leyenda, la paloma Yápankam le cuenta a Etsa la verdad sobre Iwia. En la cultura shuar, Yápankam es la Paloma Ventriblanca (Columba cayennensis).", g: "Con el amuleto, pulsa V para llamar a Yápankam. Puede ayudarte tres veces en toda la aventura." },
  aves: { t: "Las aves y sus dones", d: "Las 9 aves del juego son especies reales de la Amazonía ecuatoriana. Que Etsa revive aves soplando sus plumas viene de la leyenda.", g: "En el juego (invento): al terminar cada nivel, las aves que reviviste te dan un don permanente y te ayudan." },
};
const PERKS: { id: string; n: string; d: string; max: number }[] = [
  { id: "hp", n: "Vida +20", d: "Más vida máxima", max: 9 },
  { id: "dmg", n: "Fuerza +12%", d: "Todo tu daño sube", max: 9 },
  { id: "crit", n: "Ojo de cazador", d: "+6% de golpe crítico", max: 5 },
  { id: "pierce", n: "Dardo perforante", d: "Atraviesa un enemigo más", max: 3 },
  { id: "poison", n: "Veneno", d: "Dardos envenenan (o más fuerte)", max: 3 },
  { id: "bleed", n: "Nanki afilado", d: "El Nanki causa sangrado", max: 1 },
  { id: "burn", n: "Dardo de brasa", d: "Los dardos queman", max: 1 },
  { id: "ammo", n: "Carcaj grande", d: "+3 dardos", max: 3 },
  { id: "dash", n: "Pies ligeros", d: "El dash recarga 20% antes", max: 3 },
  { id: "bird", n: "Aves feroces", d: "+50% daño de tus aves", max: 3 },
  { id: "shield", n: "Tantar firme", d: "El escudo aguanta más", max: 2 },
];
const SHOP: { id: string; c: number }[] = [{ id: "poison", c: 4 }, { id: "ammo", c: 3 }, { id: "shield", c: 3 }, { id: "hp", c: 4 }, { id: "bleed", c: 3 }, { id: "burn", c: 4 }, { id: "dmg", c: 5 }];
const WHO: Record<string, { n: string; c: string; tag?: string }> = {
  N: { n: "Narrador", c: "#c9b48c" }, E: { n: "Etsa", c: "#ffd21a" }, I: { n: "Iwia", c: "#ff6a4a" }, IE: { n: "Iwia", c: "#ff4a2a", tag: "Enemigo" },
  Y: { n: "Yápankam", c: "#e8eef4" }, Q: { n: "???", c: "#e8eef4" }, G: { n: "Garza", c: "#b8d8e8" }, A: { n: "Espíritu ancestral", c: "#5ae8d0" }, J: { n: "Emboscado de corteza", c: "#e0b048", tag: "Enemigo" },
};
const l = (w: string, t: string): Line => ({ w, t });
const SC = (sat: number, dark: number, birds: number, huts: number, fire: boolean, sky: number, ruin: boolean): Scn => ({ sat, dark, birds, huts, fire, sky, ruin });
const CINE: Record<string, Shot[]> = {
  c1: [
    { bg: "sc", s: SC(1, 0.05, 0, 3, true, 0, true), iw: [252, 126, 2], L: [l("N", "Cada noche, Etsa tenía el mismo sueño."), l("N", "La aldea ardía entre gritos, e Iwia avanzaba entre las casas."), l("N", "Plumas cayendo por todas partes, y ni un solo pájaro en el cielo."), l("E", "¡Mamá! ¡Papá! ¿Dónde están?")] },
    { bg: "jea", etsa: [118, 126, 5], L: [l("E", "Otra vez ese sueño..."), l("N", "Etsa era apenas un niño. Vivía con Iwia, el gigante que lo crio desde pequeño.")] },
    { bg: "jea", etsa: [100, 126, 0], iw: [198, 126, 1], L: [l("E", "Buenos días, padre Iwia."), l("I", "Etsa, tengo hambre."), l("I", "Ve a la selva. Tráeme aves."), l("E", "Sí, padre. Voy a buscar aves, vuelvo antes de que anochezca.")] },
    { bg: "sc", s: SC(0.35, 0.35, 0, 0, false, 1, false), etsa: [88, 126, 1], walk: true, L: [l("N", "Etsa se internó en la selva, cada vez más lejos."), l("N", "Pero no se oía ningún canto, solo silencio y sombras."), l("E", "¿Por qué ya no cantan los pájaros?")] },
    { bg: "sc", s: SC(0.3, 0.55, 0, 0, false, 0, false), beam: true, dove: [236, 86], etsa: [86, 126, 0], L: [l("Q", "Etsa..."), l("E", "¿Quién anda ahí?"), l("N", "Una paloma de pecho claro lo miró un instante y se perdió entre los árboles.")] },
    { bg: "card", card: "Pasaron muchos años...", dur: 3.5, L: [] },
  ],
  c3: [
    { bg: "sc", s: SC(0.7, 0.05, 0, 0, false, 1, false), dove: [236, 86], etsa: [86, 126, 0], L: [l("Y", "Al fin llegaste, Etsa. Soy Yápankam."), l("Y", "Ya eres un cazador. Es hora de que conozcas la verdad."), l("E", "¿Qué verdad?")] },
    { bg: "sc", s: SC(1, 0, 16, 3, false, 2, false), lab: "ANTES", L: [l("Y", "Así era la selva antes: llena de cantos, de colores y de vida."), l("Y", "Aquí vivías con tus padres. Tu aldea era feliz.")] },
    { bg: "sc", s: SC(1, 0.05, 0, 3, true, 0, true), iw: [252, 126, 2], L: [l("Y", "Iwia los mató. Luego te llevó con él y te crio como si fuera tu padre.")] },
    { bg: "sc", s: SC(0, 0.15, 0, 3, false, 1, true), lab: "AHORA", L: [l("Y", "Cada ave que le llevas, se la come. Por eso la selva está en silencio."), l("E", "Mis pesadillas no eran sueños... eran recuerdos.")] },
    { bg: "sc", s: SC(0.7, 0.05, 0, 0, false, 1, false), dove: [236, 86], etsa: [86, 126, 0], L: [l("Y", "Pero las plumas todavía guardan el aliento de las aves. Sopla sobre ellas y volverán a vivir."), l("E", "Entonces devolveré las aves a la selva. Y Iwia pagará por lo que hizo."), l("Y", "Lleva este amuleto. Cuando de verdad me necesites, llámame y vendré."), l("N", "Recibiste el amuleto de Yápankam.")] },
  ],
  // invento del juego (no está en la leyenda): Etsa piensa en el caos junto a las aves que salvó
  r1: [
    { bg: "sc", s: SC(0.85, 0.08, 12, 0, false, 1, false), etsa: [118, 126, 0], L: [l("N", "Al dejar la Amazonía Baja, Etsa descansó junto a las aves que había salvado."), l("E", "Sombras, emboscadas, jaulas... Iwia llenó la selva de caos."), l("E", "Y yo le llevaba aves sin saber nada. También fui parte de ese caos."), l("N", "Las aves se posaron a su lado y cantaron bajito."), l("E", "Gracias. Ahora subamos juntos a la Amazonía Alta.")] },
  ],
  c5: [
    { bg: "lair", s: SC(0.55, 0.1, 0, 0, false, 3, false), iw: [262, 126, 1], etsa: [80, 126, 0], L: [l("N", "Tras la gran cascada, en la cumbre, bajo un cielo de tormenta, Iwia esperaba."), l("I", "Volviste, hijo. ¿Dónde están mis aves?"), l("E", "No soy tu hijo. Mataste a mis padres."), l("I", "Te di techo y comida. Sin mí no eres nada."), l("E", "Me diste mentiras. Te comiste el canto de toda la selva."), l("E", "Te desprecio, Iwia. Y ya no te tengo miedo."), l("IE", "¡Entonces también te devoraré a ti!")] },
  ],
  end: [
    { bg: "sc", s: SC(1, 0, 20, 2, false, 2, false), etsa: [150, 126, 0], dove: [196, 84], L: [l("N", "Iwia cayó, y su sombra se deshizo con la luz del amanecer."), l("N", "Las aves que Etsa revivió volvieron a llenar el cielo."), l("Y", "Lo lograste, Etsa. Escucha: la selva canta otra vez."), l("E", "Que nunca vuelva el silencio.")] },
  ],
};
const TUT = ["Muévete con WASD o las flechas. Camina un poco para continuar.", "Apunta con el ratón y dispara a la sombra: clic izquierdo o J.", "Pulsa Q (o la rueda del ratón) para el Nanki y golpea a la sombra con J.", "Mantén clic derecho o K (Tantar) y bloquea una espina.", "Párate sobre la pluma y mantén R para soplarla y revivir al ave.", "Recoge el chontaduro y presiona Z para comerlo", "Acércate a la paloma y pulsa E para hablar. (F: abrir · G: cosechar)"];
// Tutorial con los botones táctiles (mismo orden que TUT); y qué botón se resalta en cada paso
const TUTT = ["Muévete con el joystick (abajo a la izquierda). Camina un poco para continuar.", "Toca Atacar para disparar a la sombra: apunta sola.", "Toca Arma para cambiar al Nanki y golpea a la sombra con Atacar.", "Mantén Tantar y bloquea una espina.", "Párate sobre la pluma y mantén Revivir para soplarla y revivir al ave.", "Recoge el chontaduro y toca Comer", "Acércate a la paloma y toca Hablar."];
const TUTB = ["joy", "atk", "q", "sh", "rv", "joy", "e"];
const CODEXT: Record<string, string> = {
  tantar: "En el juego: mantén Tantar para bloquear. Si lo levantas justo a tiempo, devuelves las espinas.",
  nanki: "En el juego: arma cuerpo a cuerpo (toca Arma para cambiar). Empuja a los enemigos y puede causar sangrado.",
  chonta: "En el juego: toca Comer para comer y curarte, o guárdalo para el campamento.",
  paloma: "Con el amuleto, toca Paloma para llamar a Yápankam. Puede ayudarte tres veces en toda la aventura.",
};
const INFOT = ["CONTROLES (pantalla táctil)", "Joystick (abajo a la izquierda): moverte", "Atacar: dispara al enemigo cercano (apunta solo)", "Arma: cerbatana / Nanki · Recargar: llena los dardos", "Tantar: escudo (mantener). A tiempo = parada", "Revivir: mantén sobre la pluma · Hablar: solo hablar", "Abrir: cofre, jaula · Cosechar: chonta · Comer: curar", "Dash: esquivar (te lo da el ermitaño en el nivel 2)", "Paloma: llamar a Yápankam (3 llamadas, con el amuleto)", "Racha: golpes seguidos sin daño suben tu crítico", "Final: Salto, Dash, Soplo del Sol · Saltar: omitir"];
const HELP: HelpSec[] = [
  { t: "Movimiento y combate", rows: [
    { k: "WASD, flechas", a: "moverte" },
    { k: "Mouse", a: "apuntar" },
    { k: "Clic izq. o J", a: "atacar" },
    { k: "Q o rueda", a: "cerbatana / Nanki" },
    { k: "Espacio/Shift", a: "dash (nivel 2+)" },
    { k: "Clic der. o K", a: "Tantar (parada)" },
  ]},
  { t: "Objetos y ayuda", rows: [
    { k: "E", a: "hablar" },
    { k: "F", a: "abrir (cofre, jaula)" },
    { k: "G", a: "cosechar chontaduro" },
    { k: "R (mant.)", a: "revivir ave (pluma)" },
    { k: "Z", a: "comer chontaduro" },
    { k: "C", a: "recargar dardos" },
  ]},
  { t: "Diálogo y menú", rows: [
    { k: "V", a: "Yápankam (3 llamadas)" },
    { k: "X", a: "Soplo del Sol (final)" },
    { k: "Enter, Espacio, clic", a: "avanzar" },
    { k: "Retroceso", a: "línea anterior" },
    { k: "Tab", a: "saltar todo" },
    { k: "P / Esc", a: "pausa" },
    { k: "M", a: "sonido" },
    { k: "Shift", a: "diálogo rápido" },
  ]},
];
const HELPT: HelpSec[] = [
  { t: "Movimiento y combate", rows: [
    { k: "Joystick", a: "moverte" },
    { k: "Atacar", a: "disparar (apunta solo)" },
    { k: "Arma", a: "cerbatana / Nanki" },
    { k: "Tantar", a: "escudo (parada)" },
    { k: "Dash", a: "esquivar (desde el nivel 2)" },
    { k: "Paloma", a: "Yápankam (3 llamadas)" },
    { k: "Salto, Soplo", a: "pelea final" },
  ]},
  { t: "Objetos y ayuda", rows: [
    { k: "Hablar", a: "hablar" },
    { k: "Abrir", a: "cofre, jaula" },
    { k: "Cosechar", a: "chontaduro" },
    { k: "Revivir", a: "pluma (mantén)" },
    { k: "Comer", a: "chontaduro: curarte" },
    { k: "Recargar", a: "cerbatana" },
  ]},
  { t: "Diálogo y menú", rows: [
    { k: "Pausa", a: "menú" },
    { k: "Toca", a: "avanzar diálogo" },
    { k: "Saltar", a: "omitir diálogo" },
  ]},
];
const CREDITS = ["ETSA Y EL DEMONIO IWIA", "Equipo Pluma viva", "", "Marcelo Loor · César Lino", "Germain García · Lisneiry Torres", "", "ESPOL", "PyWeekend 19na edición", "", "Basado en la leyenda", "\"Etsa y el demonio Iwia\" (tradición shuar)", "", "DE LA LEYENDA", "Iwia mató a los padres de Etsa y lo crio como suyo.", "Iwia se comía a las aves; Etsa las cazaba para él.", "La paloma Yápankam le contó la verdad.", "Etsa revivió a las aves soplando sus plumas.", "Etsa venció a Iwia.", "", "INVENTADO PARA EL JUEGO", "La pesadilla, los años que pasan, las regiones,", "el Emboscado de corteza, los enemigos, la reflexión,", "la garza, el espíritu ancestral, el Soplo del Sol,", "el amuleto y la ayuda de la paloma,", "y los dones y la ayuda de cada ave.", "", "LAS 10 AVES", "Especies reales de la Amazonía ecuatoriana:", "Guacamayo azul y amarillo · Mirlo piconegro", "Vencejo de morete · Ermitaño piquigrande", "Carpintero crestirrojo · Halcón cazamurciélagos", "Eufonia ventrinaranja · Tucán goliblanco", "Hoacín · Paloma ventriblanca (Yápankam)", "Fuente: guiapuyo.com (aves de la región amazónica)", "", "Arte, sonido y código hechos en código.", "Sonidos sintetizados en código (Web Audio),", "inspirados en referencias de sfxmint.com y YouTube", "sugeridas por el equipo (no se usan sus archivos).", "Sin recursos de terceros.", "", "Gracias por jugar"];

function createGame(cv: HTMLCanvasElement, box: HTMLElement): () => void {
  const dc = cv.getContext("2d") as CanvasRenderingContext2D;
  const W = 320, H = 180, TS = 16, GR = 160, IWX = 246;
  const mk = (w: number, h: number): HTMLCanvasElement => { const c = document.createElement("canvas"); c.width = Math.max(1, Math.ceil(w)); c.height = Math.max(1, Math.ceil(h)); return c; };
  const g2 = (c: HTMLCanvasElement): CanvasRenderingContext2D => c.getContext("2d") as CanvasRenderingContext2D;
  const scr = mk(W, H); let g = g2(scr); const silC = mk(40, 30), silG = g2(silC); let avPg = 0;
  const rnd = (a: number, b: number): number => a + Math.random() * (b - a);
  const clamp = (v: number, a: number, b: number): number => (v < a ? a : v > b ? b : v);
  const R0 = Math.round;
  let seed = 1;
  const sr = (): number => { seed |= 0; seed = (seed + 0x6d2b79f5) | 0; let x = Math.imul(seed ^ (seed >>> 15), 1 | seed); x = (x + Math.imul(x ^ (x >>> 7), 61 | x)) ^ x; return ((x ^ (x >>> 14)) >>> 0) / 4294967296; };
  const sra = (a: number, b: number): number => a + sr() * (b - a);
  function pick<T>(a: T[]): T { return a[Math.floor(Math.random() * a.length)]; }
  const angD = (a: number, b: number): number => { let d = a - b; while (d > Math.PI) d -= Math.PI * 2; while (d < -Math.PI) d += Math.PI * 2; return d; };
  const fmt = (t: number): string => { const s = Math.floor(t); return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`; };
  const ell = (x: number, y: number, rx: number, ry: number): void => { g.beginPath(); g.ellipse(x, y, Math.max(0.5, rx), Math.max(0.5, ry), 0, 0, 6.283); g.fill(); };
  const tri = (a: number, b: number, c: number, d: number, e: number, f: number): void => { g.beginPath(); g.moveTo(a, b); g.lineTo(c, d); g.lineTo(e, f); g.closePath(); g.fill(); };
  const rect = (x: number, y: number, w: number, h: number, c: string): void => { g.fillStyle = c; g.fillRect(R0(x), R0(y), R0(w), R0(h)); };

  // ---------- fuente pixel propia: glifos 5x7 (+2 de descendente, +2 de tilde en mayúsculas) dibujados píxel a píxel ----------
  // [desplazamiento de fila, filas separadas por "/"]; "#" = píxel encendido. Glifos originales del prototipo.
  const GLY: Record<string, [number, string]> = {"A":[0,".##./#..#/#..#/####/#..#/#..#/#..#"],"B":[0,"###./#..#/#..#/###./#..#/#..#/###."],"C":[0,".###/#.../#.../#.../#.../#.../.###"],"D":[0,"###./#..#/#..#/#..#/#..#/#..#/###."],"E":[0,"####/#.../#.../###./#.../#.../####"],"F":[0,"####/#.../#.../###./#.../#.../#..."],"G":[0,".###/#.../#.../#.##/#..#/#..#/.###"],"H":[0,"#..#/#..#/#..#/####/#..#/#..#/#..#"],"I":[0,"###/.#./.#./.#./.#./.#./###"],"J":[0,"..##/...#/...#/...#/...#/#..#/.##."],"K":[0,"#..#/#.#./##../#.../##../#.#./#..#"],"L":[0,"#.../#.../#.../#.../#.../#.../####"],"M":[0,"#...#/##.##/#.#.#/#.#.#/#...#/#...#/#...#"],"N":[0,"#..#/##.#/##.#/#.##/#.##/#..#/#..#"],"O":[0,".##./#..#/#..#/#..#/#..#/#..#/.##."],"P":[0,"###./#..#/#..#/###./#.../#.../#..."],"Q":[0,".##./#..#/#..#/#..#/#..#/#.##/.###"],"R":[0,"###./#..#/#..#/###./#.#./#..#/#..#"],"S":[0,".###/#.../#.../.##./...#/...#/###."],"T":[0,"###/.#./.#./.#./.#./.#./.#."],"U":[0,"#..#/#..#/#..#/#..#/#..#/#..#/.##."],"V":[0,"#...#/#...#/#...#/.#.#./.#.#./.#.#./..#.."],"W":[0,"#...#/#...#/#...#/#.#.#/#.#.#/##.##/#...#"],"X":[0,"#..#/#..#/.##./.##./.##./#..#/#..#"],"Y":[0,"#...#/#...#/.#.#./..#../..#../..#../..#.."],"Z":[0,"####/...#/..#./.##./.#../#.../####"],"a":[0,"..../..../.##./...#/.###/#..#/.###"],"b":[0,"#.../#.../###./#..#/#..#/#..#/###."],"c":[0,".../.../.##/#../#../#../.##"],"d":[0,"...#/...#/.###/#..#/#..#/#..#/.###"],"e":[0,"..../..../.##./#..#/####/#.../.###"],"f":[0,"..#/.#./###/.#./.#./.#./.#."],"g":[0,"..../..../.###/#..#/#..#/.###/...#/...#/.##."],"h":[0,"#.../#.../###./#..#/#..#/#..#/#..#"],"i":[0,"./#/./#/#/#/#"],"j":[0,"../.#/../.#/.#/.#/.#/.#/#."],"k":[0,"#../#../#.#/#.#/##./#.#/#.#"],"l":[0,"#./#./#./#./#./#./.#"],"m":[0,"...../...../####./#.#.#/#.#.#/#.#.#/#.#.#"],"n":[0,"..../..../###./#..#/#..#/#..#/#..#"],"o":[0,"..../..../.##./#..#/#..#/#..#/.##."],"p":[0,"..../..../###./#..#/#..#/#..#/###./#.../#..."],"q":[0,"..../..../.###/#..#/#..#/#..#/.###/...#/...#"],"r":[0,".../.../#.#/##./#../#../#.."],"s":[0,".../.../.##/#../.#./..#/##."],"t":[0,".#./.#./###/.#./.#./.#./..#"],"u":[0,"..../..../#..#/#..#/#..#/#..#/.###"],"v":[0,".../.../#.#/#.#/#.#/#.#/.#."],"w":[0,"...../...../#...#/#.#.#/#.#.#/#.#.#/.#.#."],"x":[0,".../.../#.#/#.#/.#./#.#/#.#"],"y":[0,"..../..../#..#/#..#/#..#/#..#/.###/...#/.##."],"z":[0,"..../..../####/...#/.##./#.../####"],"0":[0,".##./#..#/#.##/#..#/##.#/#..#/.##."],"1":[0,".#/##/.#/.#/.#/.#/.#"],"2":[0,".##./#..#/...#/..#./.#../#.../####"],"3":[0,"###./...#/...#/.##./...#/...#/###."],"4":[0,"#..#/#..#/#..#/####/...#/...#/...#"],"5":[0,"####/#.../#.../###./...#/...#/###."],"6":[0,".##./#.../#.../###./#..#/#..#/.##."],"7":[0,"####/...#/...#/..#./..#./.#../.#.."],"8":[0,".##./#..#/#..#/.##./#..#/#..#/.##."],"9":[0,".##./#..#/#..#/.###/...#/...#/.##."]," ":[0,"../../../../../../.."],".":[0,"././././././#"],",":[0,"././././././#/#"],":":[0,"././#/./././#"],";":[0,"././#/./././#/#"],"!":[0,"#/#/#/#/#/./#"],"?":[0,".##./#..#/...#/..#./.#../..../.#.."],"'":[0,"#/#/././././."],"\"":[0,"#.#/#.#/.../.../.../.../..."],"-":[0,".../.../.../###/.../.../..."],"—":[0,"...../...../...../#####/...../...../....."],"+":[0,".../.../.#./###/.#./.../..."],"/":[0,"...#/...#/..#./.##./.#../#.../#..."],"(":[0,".#/#./#./#./#./#./.#"],")":[0,"#./.#/.#/.#/.#/.#/#."],"%":[0,"#..#/...#/..#./.##./.#../#.../#..#"],"·":[0,"./././#/././."],"×":[0,".../.../#.#/.#./#.#/.../..."],"=":[0,".../.../###/.../###/.../..."],"<":[0,".../..#/.#./#../.#./..#/..."],">":[0,".../#../.#./..#/.#./#../..."],"[":[0,"##/#./#./#./#./#./##"],"]":[0,"##/.#/.#/.#/.#/.#/##"],"#":[0,"...../.#.#./#####/.#.#./#####/.#.#./....."],"*":[0,".../#.#/.#./#.#/.../.../..."],"_":[0,"..../..../..../..../..../..../####"],"←":[0,"...../...../.#.../#####/.#.../...../....."],"→":[0,"...../...../...#./#####/...#./...../....."],"↑":[0,"..#../.###./#.#.#/..#../..#../..#../....."],"↓":[0,"..#../..#../..#../#.#.#/.###./..#../....."],"⇧":[0,"..#../.#.#./#...#/.#.#./.#.#./.###./....."],"▸":[0,"..../#.../##../###./##../#.../...."],"✓":[0,"...../....#/...#./#.#../.#.../...../....."],"•":[0,".../.../.#./###/.#./.../..."],"▼":[0,"...../...../#####/.###./..#../...../....."],"»":[0,"...../#.#../.#.#./..#.#/.#.#./#.#../....."],"◂":[0,"..../...#/..##/.###/..##/...#/...."],"¡":[0,"././#/./#/#/#/#/#"],"¿":[0,"..../..../..#./..../..#./.#../#.../#..#/.##."],"á":[0,"...#/..#./.##./...#/.###/#..#/.###"],"é":[0,"...#/..#./.##./#..#/####/#.../.###"],"ó":[0,"...#/..#./.##./#..#/#..#/#..#/.##."],"ú":[0,"...#/..#./#..#/#..#/#..#/#..#/.###"],"í":[0,".#/#./../.#/.#/.#/.#"],"ñ":[0,".#.#/#.#./###./#..#/#..#/#..#/#..#"],"ü":[0,"..../#..#/#..#/#..#/#..#/#..#/.###"],"Á":[-2,"...#/..#./.##./#..#/#..#/####/#..#/#..#/#..#"],"É":[-2,"...#/..#./####/#.../#.../###./#.../#.../####"],"Í":[-2,"..#/.#./###/.#./.#./.#./.#./.#./###"],"Ó":[-2,"...#/..#./.##./#..#/#..#/#..#/#..#/#..#/.##."],"Ú":[-2,"...#/..#./#..#/#..#/#..#/#..#/#..#/#..#/.##."],"Ñ":[-2,".#.#/#.#./#..#/##.#/##.#/#.##/#.##/#..#/#..#"],"Ü":[-2,"..../#..#/#..#/#..#/#..#/#..#/#..#/#..#/.##."]};
  const GL = new Map<string, { w: number; px: number[] }>();
  for (const k of Object.keys(GLY)) { const [o, s] = GLY[k], rows = s.split("/"), px: number[] = []; rows.forEach((r: string, y: number) => { for (let x = 0; x < r.length; x++) if (r[x] === "#") px.push(x, y + o); }); GL.set(k, { w: rows[0].length, px }); }
  const glyph = (ch: string): { w: number; px: number[] } => GL.get(ch) || GL.get(ch.normalize("NFD").charAt(0)) || (GL.get("?") as { w: number; px: number[] });
  // tamaño pedido -> escala entera (1, 2 o 4) y negrita de 1 px para 10-12
  const fsc = (sz: number): number => (sz >= 26 ? 4 : sz >= 13 ? 2 : 1);
  const fbd = (_sz: number): number => 0;
  function tw(s: string, sz: number): number { const sc = fsc(sz), b = fbd(sz); let w = 0; for (const ch of s) w += (glyph(ch).w + 1 + b) * sc; return Math.max(0, w - sc); }
  const tc = new Map<string, HTMLCanvasElement>();
  function timg(s: string, c: string, sz: number): HTMLCanvasElement {
    const key = sz + "|" + c + "|" + s, got = tc.get(key);
    if (got) return got;
    if (tc.size > 900) tc.clear();
    const sc = fsc(sz), b = fbd(sz), w = tw(s, sz) + 1 + b * sc, h = 11 * sc + 1, im = mk(Math.max(1, w), h), ig = g2(im);
    const passes: [string, number][] = [["#120a06", 1], [c, 0]];
    for (const [col, d] of passes) { ig.fillStyle = col; let x = 0; for (const ch of s) { const gg = glyph(ch); for (let i = 0; i < gg.px.length; i += 2) for (let k = 0; k <= b; k++) ig.fillRect(x + (gg.px[i] + k) * sc + d, (gg.px[i + 1] + 2) * sc + d, sc, sc); x += (gg.w + 1 + b) * sc; } }
    tc.set(key, im); return im;
  }
  function tx(s: string, x: number, y: number, c: string, sz: number, al: number, n?: number): number {
    if (!s) return 0;
    const im = timg(s, c, sz), w = im.width, sc = fsc(sz);
    const X = R0(al === 1 ? x - w / 2 : al === 2 ? x - w : x), Y = R0(y) + 1 - 2 * sc;
    if (n !== undefined && n < s.length) { const sw = tw(s.slice(0, Math.max(0, n)), sz) + 1; if (sw > 1) g.drawImage(im, 0, 0, Math.min(sw, w), im.height, X, Y, Math.min(sw, w), im.height); }
    else g.drawImage(im, X, Y);
    return w;
  }
  function wrapT(s: string, mw: number, sz: number): string[] {
    const out: string[] = []; let line = "";
    for (const w of s.split(" ")) { const t = line ? line + " " + w : w; if (tw(t, sz) > mw && line) { out.push(line); line = w; } else line = t; }
    if (line) out.push(line); return out;
  }

  // ---------- sprites ----------
  function spr(rows: string[], pal: Record<string, string>): HTMLCanvasElement {
    const c = mk(rows[0].length, rows.length), cg = g2(c);
    for (let y = 0; y < rows.length; y++) for (let x = 0; x < rows[y].length; x++) { const col = pal[rows[y][x]]; if (col) { cg.fillStyle = col; cg.fillRect(x, y, 1, 1); } }
    return c;
  }
  function whiteOf(src: HTMLCanvasElement): HTMLCanvasElement { const c = mk(src.width, src.height), cg = g2(c); cg.drawImage(src, 0, 0); cg.globalCompositeOperation = "source-in"; cg.fillStyle = "#ffffff"; cg.fillRect(0, 0, c.width, c.height); return c; }
  const EFR = EF.map((s: string) => spr(s.split("|"), EPAL)), EWH = EFR.map((c: HTMLCanvasElement) => whiteOf(c));
  function etsaAmuLocal(f: number): { mode: "side" | "front" | "back"; px: number; py: number } {
    const bob = (f === 2 || f === 4 || f === 6 || f === 8) ? 1 : 0;
    if (f < 5) return { mode: "side", px: -4, py: -11 + bob };
    const back = scene === "top" && P.fy < 0 && Math.abs(P.fx) < Math.abs(P.fy) * 0.8;
    if (back) return { mode: "back", px: -1, py: -17 + bob };
    return { mode: "front", px: -1, py: -13 + bob };
  }
  function drawPendant(ax: number, ay: number, sc: number, glow: number, big: boolean): void {
    const X = R0(ax), Y = R0(ay), s = sc < 1 ? 1 : sc;
    if (glow > 0) {
      const ga = g.globalAlpha;
      g.globalAlpha = ga * (0.1 + 0.25 * glow);
      g.fillStyle = glow > 0.7 ? "#fff6c8" : "#ffe28a";
      const d = big ? [[-3, -1], [3, -1], [0, -4], [0, 3]] : [[-2, -1], [2, -1], [0, -3], [0, 2]];
      for (const q of d) g.fillRect(X + q[0] * s, Y + q[1] * s, s, s);
      g.globalAlpha = ga;
    }
    const p = (x: number, y: number, c: string): void => { g.fillStyle = c; g.fillRect(X + x * s, Y + y * s, s, s); };
    const O = "#1c0e08", H = "#fff6c8", G = "#e8c860", M = "#b08830", C = "#1c0e08";
    if (big) {
      p(0, -3, C);
      p(-2, -2, O); p(-1, -2, G); p(0, -2, H); p(1, -2, G); p(2, -2, O);
      p(-2, -1, O); p(-1, -1, G); p(0, -1, G); p(1, -1, G); p(2, -1, O);
      p(-2, 0, O); p(-1, 0, G); p(0, 0, G); p(1, 0, G); p(2, 0, O);
      p(-2, 1, O); p(-1, 1, G); p(0, 1, G); p(1, 1, G); p(2, 1, O);
      p(-1, 2, O); p(0, 2, M); p(1, 2, O);
      p(0, 3, O);
    } else {
      p(0, -3, C);
      p(-1, -2, O); p(0, -2, H); p(1, -2, O);
      p(-1, -1, O); p(0, -1, G); p(1, -1, O);
      p(-1, 0, O); p(0, 0, M); p(1, 0, O);
      p(0, 1, O);
    }
  }
  function drawAmulet(ax: number, ay: number, glow: number): void { drawPendant(ax, ay, 1, glow, false); }
  function drawEtsaCollar(mode: "side" | "front" | "back", px: number, py: number, sc: number, glow: number, big?: boolean): void {
    const X = R0(px), Y = R0(py), s = sc < 1 ? 1 : sc, C = "#1c0e08";
    const p = (x: number, y: number, c: string): void => { g.fillStyle = c; g.fillRect(X + x * s, Y + y * s, s, s); };
    const useBig = big === undefined ? mode === "front" : big;
    if (mode === "back") {
      p(-2, -1, C); p(-1, -1, C); p(0, -1, C); p(1, -1, C); p(2, -1, C);
      p(-2, 0, C); p(2, 0, C);
      return;
    }
    if (mode === "front") {
      p(-3, -4, C); p(3, -4, C);
      p(-2, -4, C); p(2, -4, C);
      p(-2, -3, C); p(2, -3, C);
      p(-1, -3, C); p(1, -3, C);
      p(0, -3, C);
    } else {
      p(-2, -6, C); p(1, -6, C);
      p(-2, -5, C); p(1, -5, C);
      p(-1, -4, C); p(0, -4, C);
    }
    drawPendant(px, py, sc, glow, useBig);
  }
  function drawWornCollar(feetX: number, feetY: number, f: number, flip: boolean): void {
    if (!amuWornVis()) return;
    const a = etsaAmuLocal(f), gl = amuFlash > 0 ? Math.min(1, amuFlash * 3) : 0;
    g.save(); g.translate(R0(feetX), R0(feetY)); if (flip) g.scale(-1, 1);
    drawEtsaCollar(a.mode, a.px, a.py, 1, a.mode === "back" ? 0 : gl);
    g.restore();
  }
  function amuWornVis(): boolean {
    if (scene === "cine" && cineId === "c3") {
      if (isAfterAmuLine()) return true;
      if (isAmuLine() && (amuDone || amuFly >= 2)) return true;
      return false;
    }
    return amu();
  }
  function drawEtsa(x: number, y: number, f: number, flip: boolean, white: boolean): void {
    const im = (white ? EWH : EFR)[f] || EFR[0];
    g.save(); g.translate(R0(x), R0(y)); if (flip) g.scale(-1, 1); g.drawImage(im, -11, -31);
    if (amuWornVis() && scene !== "top") { const a = etsaAmuLocal(f); drawEtsaCollar(a.mode, a.px, a.py, 1, 0); }
    g.restore();
  }
  const DFR = DOVE.map((s: string) => spr(s.split("|"), DPAL));
  const DPALB: Record<string, string> = { ...DPAL, y: DPAL.w, Y: DPAL.l, c: DPAL.w, C: DPAL.l };
  const DFRB = DOVE.map((s: string) => spr(s.split("|"), DPALB));
  function doveCollarVis(): boolean {
    if (scene === "cine" && cineId === "c3") {
      if (isAfterAmuLine()) return false;
      if (isAmuLine() && amuFly >= 0.4) return false;
      return true;
    }
    return !amu();
  }
  function doveFrm(f: number): HTMLCanvasElement {
    const ims = doveCollarVis() ? DFR : DFRB;
    return ims[f] || ims[0];
  }
  // Yápankam flotando (sprite grande): penacho curvo hacia atrás, pectoral con colgante, cola larga; vaivén y chispas
  function doveBig(x: number, y: number, t: number, flip: boolean, sparks: boolean): void {
    const f = [0, 1, 0, 2][Math.floor(t * 2.5) % 4], X = R0(x), Y = R0(y + Math.sin(t * 2) * 2);
    g.save(); g.translate(X, Y); if (flip) g.scale(-1, 1); g.drawImage(doveFrm(f), -16, -19); g.restore();
    if (!sparks) return;
    const S = [[-14, -14], [12, -18], [16, -4], [-10, 2], [4, -22], [-18, -4]];
    S.forEach((p: number[], i: number) => { const a = Math.sin(t * 3 + i * 1.7); if (a < 0.1) return; g.globalAlpha = a; const sx = X + (flip ? -p[0] : p[0]), sy = Y + p[1]; g.fillStyle = "#ffffff"; g.fillRect(sx, sy, 1, 1); if (a > 0.7) { g.fillStyle = "#d8f4ff"; g.fillRect(sx - 1, sy, 1, 1); g.fillRect(sx + 1, sy, 1, 1); g.fillRect(sx, sy - 1, 1, 1); g.fillRect(sx, sy + 1, 1, 1); } g.globalAlpha = 1; });
    for (let i = 0; i < 3; i++) { const k = (t * 0.6 + i / 3) % 1; g.globalAlpha = 1 - k; g.fillStyle = "#c8ecff"; g.fillRect(X + (flip ? 1 : -1) * (-6 + i * 7), Y + 6 + R0(k * 14), 1, 2); } g.globalAlpha = 1;
  }
  const BC: Record<BK, string[]> = { guacamayo: ["#2a6ad8", "#1d4fb0", "#ffc21a"], mirlo: ["#7a5a3a", "#5a4028", "#a8865e"], vencejo: ["#4a423c", "#2e2824", "#8a8078"], ermitano: ["#6a7a3a", "#4a5a28", "#e8d8b8"], carpintero: ["#1a1a1a", "#2a2a2a", "#e02a1a"], halcon: ["#2a2a36", "#1a1a24", "#c0502a"], eufonia: ["#1a2448", "#141a38", "#ffb21a"], tucan: ["#141418", "#22222a", "#f4f4ee"], hoacin: ["#7a5230", "#b0602a", "#e8c070"], perico: ["#4ac04a", "#2a4ad8", "#ffd21a"], paloma: ["#e8e8ee", "#b8bcc8", "#e07a8a"], garza: ["#f0f0f0", "#c8d0d8", "#e8b020"] };
  function bird(x: number, y: number, k: BK, fl: number, flip: boolean, s: number): void {
    const c = BC[k]; g.save(); g.translate(R0(x), R0(y)); g.scale(flip ? -s : s, s);
    const up = Math.sin(fl) > 0;
    if (k === "garza") { g.fillStyle = c[1]; g.fillRect(-1, 2, 1, 6); g.fillRect(1, 2, 1, 6); g.fillStyle = c[0]; g.fillRect(-4, -2, 7, 5); g.fillRect(2, -8, 2, 6); g.fillRect(3, -9, 3, 2); g.fillStyle = c[1]; g.fillRect(-4, -1, 4, 3); g.fillStyle = c[2]; g.fillRect(6, -8, 4, 1); g.fillStyle = "#000"; g.fillRect(4, -9, 1, 1); g.restore(); return; }
    g.fillStyle = c[1];
    if (up) { g.fillRect(-3, -6, 3, 4); g.fillRect(0, -5, 2, 3); } else { g.fillRect(-3, 1, 3, 3); g.fillRect(0, 1, 2, 2); }
    g.fillStyle = c[0]; g.fillRect(-4, -2, 7, 4); g.fillRect(2, -4, 3, 3);
    g.fillStyle = c[1]; g.fillRect(-7, -1, 3, 2);
    const R2 = (x: number, y: number, w: number, h: number, col: string): void => { g.fillStyle = col; g.fillRect(x, y, w, h); };
    R2(3, -3, 1, 1, "#000");
    if (k === "guacamayo") { R2(-3, 0, 6, 2, c[2]); R2(-11, -1, 5, 1, c[0]); R2(3, -2, 2, 1, "#f4f4f4"); R2(5, -3, 2, 2, "#111"); }
    else if (k === "mirlo") { R2(-3, 0, 5, 2, c[2]); R2(5, -3, 2, 1, "#111"); }
    else if (k === "vencejo") { R2(-6, up ? -8 : 2, 5, 2, c[1]); R2(1, up ? -7 : 2, 4, 2, c[1]); R2(-9, -2, 2, 1, c[1]); R2(-9, 1, 2, 1, c[1]); R2(5, -3, 1, 1, "#333"); }
    else if (k === "ermitano") { R2(-3, 0, 5, 2, c[2]); R2(5, -3, 4, 1, "#222"); R2(9, -2, 1, 1, "#222"); R2(-10, -1, 3, 1, "#f0f0f0"); }
    else if (k === "carpintero") { R2(1, -6, 3, 2, c[2]); R2(2, -4, 3, 2, c[2]); R2(1, -1, 3, 1, "#f0f0f0"); R2(-3, 0, 5, 2, "#d8c890"); R2(-2, 1, 1, 1, "#1a1a1a"); R2(0, 1, 1, 1, "#1a1a1a"); R2(5, -3, 2, 1, "#cfcfcf"); R2(3, -3, 1, 1, "#ffe08a"); }
    else if (k === "halcon") { R2(3, -2, 2, 1, "#f0e8d8"); R2(-3, 0, 5, 2, c[2]); R2(5, -3, 1, 2, "#e8c040"); }
    else if (k === "eufonia") { R2(3, -4, 2, 1, "#ffd21a"); R2(-3, 0, 6, 2, c[2]); R2(2, -1, 2, 1, "#ffd21a"); R2(5, -3, 1, 1, "#333"); }
    else if (k === "tucan") { R2(2, -1, 2, 2, c[2]); R2(5, -4, 5, 2, "#1a1a1a"); R2(5, -4, 5, 1, "#e8c020"); R2(5, -2, 4, 1, "#8a2a1a"); R2(3, -3, 1, 1, "#3a8ad8"); R2(-6, 1, 2, 1, "#d82a2a"); }
    else if (k === "hoacin") { R2(2, -7, 1, 3, c[2]); R2(3, -8, 1, 3, c[2]); R2(4, -7, 1, 2, c[2]); R2(3, -3, 2, 2, "#3a7ad8"); R2(4, -3, 1, 1, "#e02a1a"); R2(-3, 0, 5, 2, "#d8b070"); R2(5, -2, 1, 1, "#555"); }
    else if (k === "perico") { R2(-2, 0, 3, 1, c[2]); R2(5, -3, 1, 2, "#f0e0b0"); }
    else if (k === "paloma") { R2(1, -7, 1, 3, "#ffffff"); R2(2, -9, 1, 4, "#ffffff"); R2(3, -8, 1, 3, "#ffffff"); R2(0, -8, 1, 1, "#eaf0f6"); R2(4, -9, 1, 1, "#eaf0f6"); R2(5, -3, 1, 1, "#c4b4aa"); if (doveCollarVis()) { R2(2, 0, 3, 1, "#e8c860"); R2(3, 1, 1, 1, "#a8e0f0"); } R2(-11, -1, 4, 2, c[0]); R2(-13, 0, 2, 2, c[1]); R2(-14, 2, 2, 1, c[0]); R2(-12, 3, 1, 1, c[1]); }
    else R2(5, -3, 2, 1, c[2]);
    g.restore();
  }
  function featherIco(x: number, y: number, sp: BK, a: number): void {
    const c = BC[sp]; g.save(); g.translate(R0(x), R0(y)); g.rotate(a);
    g.fillStyle = "#e8e0c8"; g.fillRect(0, -5, 1, 10); g.fillStyle = c[0]; g.fillRect(-2, -5, 2, 7); g.fillStyle = c[2]; g.fillRect(1, -5, 2, 6); g.fillStyle = c[1]; g.fillRect(-1, -7, 3, 2);
    g.restore();
  }
  // Marco de interfaz con zigzag y rombos (inspiración geométrica, abstracta)
  function birdSil(x: number, y: number, k: BK): void {
    silG.globalCompositeOperation = "source-over"; silG.clearRect(0, 0, 40, 30); const og = g; g = silG; bird(20, 15, k, 0, false, 1); g = og;
    silG.globalCompositeOperation = "source-in"; silG.fillStyle = "#0c0806"; silG.fillRect(0, 0, 40, 30); silG.globalCompositeOperation = "source-over";
    g.drawImage(silC, R0(x) - 20, R0(y) - 15);
  }
  function frameBox(x: number, y: number, w: number, h: number, acc?: string): void {
    x = R0(x); y = R0(y); w = R0(w); h = R0(h);
    rect(x, y, w, h, "rgba(16,10,8,0.9)");
    rect(x, y, w, 1, "#0a0605"); rect(x, y + h - 1, w, 1, "#0a0605"); rect(x, y, 1, h, "#0a0605"); rect(x + w - 1, y, 1, h, "#0a0605");
    rect(x + 1, y + 1, w - 2, 1, "#8a5a2a"); rect(x + 1, y + h - 2, w - 2, 1, "#8a5a2a"); rect(x + 1, y + 1, 1, h - 2, "#8a5a2a"); rect(x + w - 2, y + 1, 1, h - 2, "#8a5a2a");
    const a = acc || "#b5201c";
    for (let i = x + 4; i < x + w - 4; i += 4) { rect(i, y + 2 + ((i >> 2) % 2), 2, 1, a); if (h > 24) rect(i, y + h - 3 - ((i >> 2) % 2), 2, 1, a); }
    for (const [cx, cy] of [[x + 1, y + 1], [x + w - 2, y + 1], [x + 1, y + h - 2], [x + w - 2, y + h - 2]]) { rect(cx, cy - 1, 1, 3, "#ffd21a"); rect(cx - 1, cy, 3, 1, "#ffd21a"); }
  }
  function wIcon(w: number, x: number, y: number): void {
    if (w === 0) { rect(x - 7, y, 14, 2, "#6a4426"); rect(x - 7, y, 3, 2, "#3a2414"); rect(x + 6, y - 1, 2, 4, "#c9b48c"); }
    else { g.save(); g.translate(x, y); g.rotate(-0.7); rect(-8, 0, 15, 2, "#7a4a24"); rect(7, -1, 4, 4, "#d8d0c0"); rect(-6, 2, 2, 3, "#e8262b"); rect(-4, 2, 2, 3, "#2a74e8"); g.restore(); }
  }

  // ---------- audio sintetizado ----------
  let ac: AudioContext | null = null, master: GainNode | null = null, nb: AudioBuffer | null = null, muted = false;
  function ensureAudio(): void {
    try {
      if (!ac) { const w = window as unknown as { AudioContext?: typeof AudioContext; webkitAudioContext?: typeof AudioContext }; const AC = w.AudioContext || w.webkitAudioContext; if (AC) { ac = new AC(); master = ac.createGain(); master.gain.value = 0.7; master.connect(ac.destination); nb = ac.createBuffer(1, ac.sampleRate, ac.sampleRate); const d = nb.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; } }
      if (ac && ac.state === "suspended") void ac.resume();
    } catch (err) { ac = null; }
  }
  function tone(f: number, dur: number, type: OscillatorType, vol: number, slide: number, delay?: number): void {
    if (!ac || !master || muted) return;
    try { const now = ac.currentTime + (delay || 0), o = ac.createOscillator(), gg = ac.createGain(); o.type = type; o.frequency.setValueAtTime(f, now); if (slide) o.frequency.exponentialRampToValueAtTime(Math.max(30, f + slide), now + dur); gg.gain.setValueAtTime(0.0001, now); gg.gain.exponentialRampToValueAtTime(vol, now + Math.min(0.02, dur * 0.3)); gg.gain.exponentialRampToValueAtTime(0.0001, now + dur); o.connect(gg); gg.connect(master); o.start(now); o.stop(now + dur + 0.05); } catch (err) { /* */ }
  }
  function noise(dur: number, f: number, q: number, vol: number, delay?: number): void {
    if (!ac || !master || !nb || muted) return;
    try { const now = ac.currentTime + (delay || 0), s = ac.createBufferSource(), fl = ac.createBiquadFilter(), gg = ac.createGain(); s.buffer = nb; fl.type = "bandpass"; fl.frequency.value = f; fl.Q.value = q; gg.gain.setValueAtTime(0.0001, now); gg.gain.exponentialRampToValueAtTime(vol, now + dur * 0.3); gg.gain.exponentialRampToValueAtTime(0.0001, now + dur); s.connect(fl); fl.connect(gg); gg.connect(master); s.start(now); s.stop(now + dur + 0.05); } catch (err) { /* */ }
  }
  // ---- sonidos originales hechos con Web Audio (osciladores + ruido filtrado; ningún archivo externo) ----
  // Todos pasan por tone()/noise(), que no suenan si está en silencio (M) o si no hay AudioContext.
  function roar(big: boolean): void {
    const d = big ? 1.6 : 0.95, v = big ? 0.07 : 0.05, n = big ? 16 : 9;
    tone(big ? 96 : 120, d, "sawtooth", v, big ? -56 : -60); tone(big ? 72 : 90, d * 0.95, "sawtooth", v * 0.8, -36, 0.03); tone(big ? 48 : 60, d, "square", v * 0.3, -16, 0.05);
    noise(d * 0.9, 380, 0.6, v * 1.1); noise(d * 0.6, 900, 0.9, v * 0.45, 0.08);
    for (let i = 0; i < n; i++) noise(0.05, 200 + (i % 3) * 70, 1.4, v * 0.6, (i * d) / n);
  }
  function growl(): void { for (let i = 0; i < 10; i++) noise(0.06, 150 + Math.random() * 90, 1.8, 0.04, i * 0.07); tone(68, 0.75, "sawtooth", 0.035, -20); }
  function flap(): void { for (let i = 0; i < 6; i++) { noise(0.07, 600 + i * 40, 0.9, 0.05 * (1 - i * 0.12), i * 0.11); noise(0.04, 2200, 1.2, 0.014, i * 0.11 + 0.03); } }
  let stepT = 0, ambT = 0, fireT = 0, motI = 0;
  function footstep(dt: number, moving: boolean): void {
    if (!moving) { stepT = Math.min(stepT, 0.06); return; }
    stepT -= dt; if (stepT > 0) return; stepT = 0.3;
    noise(0.06, 1800 + Math.random() * 1400, 1.6, 0.011); noise(0.05, 700 + Math.random() * 400, 1.2, 0.006, 0.025);
  }
  function ambience(dt: number): void {
    if (!ac || muted) return;
    if (scene === "top" && STAGES[stageI].id === "b2" && ov === "") { ambT -= dt; if (ambT <= 0) { ambT = 0.18 + Math.random() * 0.4; tone(1500 + Math.random() * 1100, 0.07, "sine", 0.006 + Math.random() * 0.008, -(500 + Math.random() * 600)); if (Math.random() < 0.3) noise(0.9, 300 + Math.random() * 300, 0.4, 0.004); } }
    if (scene === "cine") { const sh = cine[cineI]; if (sh && sh.s && (sh.s as Scn).fire) { fireT -= dt; if (fireT <= 0) { fireT = 0.04 + Math.random() * 0.12; noise(0.03, 2000 + Math.random() * 2500, 2.5, 0.01 + Math.random() * 0.02); if (Math.random() < 0.25) noise(0.4, 250, 0.5, 0.012); } } }
  }
  const MOT = [440, 523.25, 659.25, 587.33, 523.25, 440, 392, 440, 0, 523.25, 587.33, 659.25, 783.99, 659.25, 587.33, 523.25];
  const BOSSB = [55, 55, 65.41, 55, 77.78, 55, 65.41, 61.74];
  function chirp(sp: BK, d?: number): void {
    const z = d || 0;
    if (sp === "guacamayo") { tone(900, 0.18, "sawtooth", 0.02, -400, z); tone(800, 0.16, "sawtooth", 0.018, -350, z + 0.2); }
    else if (sp === "mirlo") { tone(1600, 0.1, "sine", 0.03, 300, z); tone(1900, 0.12, "sine", 0.03, -400, z + 0.12); tone(1500, 0.14, "sine", 0.03, 200, z + 0.26); }
    else if (sp === "vencejo") { for (let i = 0; i < 4; i++) tone(3200 + i * 120, 0.04, "square", 0.01, -400, z + i * 0.05); }
    else if (sp === "ermitano") { tone(4000, 0.05, "sine", 0.025, -800, z); tone(4200, 0.05, "sine", 0.025, -800, z + 0.12); }
    else if (sp === "carpintero") { for (let i = 0; i < 6; i++) noise(0.03, 1800, 3, 0.05, z + i * 0.045); }
    else if (sp === "halcon") { for (let i = 0; i < 4; i++) tone(2200, 0.07, "sawtooth", 0.015, -300, z + i * 0.09); }
    else if (sp === "eufonia") { tone(2600, 0.08, "sine", 0.03, -600, z); tone(2400, 0.1, "sine", 0.03, -500, z + 0.11); }
    else if (sp === "tucan") { tone(700, 0.12, "triangle", 0.04, -200, z); tone(650, 0.12, "triangle", 0.04, -200, z + 0.15); }
    else if (sp === "hoacin") { noise(0.35, 500, 1.5, 0.05, z); tone(200, 0.3, "sawtooth", 0.02, -60, z); }
    else if (sp === "paloma") { tone(520, 0.2, "sine", 0.03, -80, z); tone(480, 0.3, "sine", 0.03, -60, z + 0.25); }
    else { tone(1300, 0.1, "square", 0.015, -300, z); tone(1000, 0.14, "square", 0.015, -200, z + 0.12); }
  }
  // canto de agradecimiento al terminar un nivel: melodía + el canto de cada ave nueva
  function thanks(list: Sp[]): void { if (!list.length) return; [0, 2, 4, 7].forEach((n: number, i: number) => tone(PEN[n] * 2, 0.3, "triangle", 0.035, 0, 0.1 + i * 0.14)); list.forEach((s: Sp, i: number) => { chirp(s, 0.75 + i * 0.5); chirp(s, 1.0 + i * 0.5); }); }
  const thud = (v: number): void => { tone(55, 0.35, "sine", v, -20); noise(0.25, 120, 1, v * 0.8); };
  const PEN = [220, 261.6, 293.7, 329.6, 392, 440, 523.3, 587.3];

  // ---------- build de depuración vs release ----------
  // Release por defecto (la Page). Depuración solo con ?debug=1 en la URL: ganchos window.__etsa,
  // «Elegir sección (para el equipo)» y el registro de enemigos en la consola.
  const DEBUG = ((): boolean => { try { return new URLSearchParams(window.location.search).get("debug") === "1"; } catch (err) { return false; } })();
  // ---------- estado global ----------
  let scene: Scene = "title", ov: Ov = "", sT = 0, stageI = 0, menuSel = 0, infoPage = 0;
  const newRun = (): Run => ({ lvl: 1, exp: 0, hp: 100, maxHp: 100, cht: 0, birds: [], party: [], pk: {}, dmg: 1, crit: 0.08, pierce: 0, poison: 0, bleed: 0, burn: 0, ammoMax: 8, dashMul: 1, shield: 1, birdDmg: 1, time: 0, revived: 0, kills: 0, seen: [], flags: [], dove: 0 });
  let R: Run = newRun(), ck: Run = newRun();
  const clone = (r: Run): Run => JSON.parse(JSON.stringify(r)) as Run;
  const pk = (id: string): number => R.pk[id] || 0;
  const nextExp = (): number => 30 + R.lvl * 22;
  let shake = 0, stop = 0, hurtFl = 0, banner = "", bannerT = 0, bigCard = "", bigT = 0, chtShow = 0, pendLv = 0, lvOpts: string[] = [], relFlash = 0, relTip = 0, relHold = false, relTaught = false;
  let codexK = ""; const codexQ: string[] = [];
  let btns: Btn[] = [];
  // entrada
  const keys: Record<string, boolean> = {}, hit: Record<string, boolean> = {};
  let mx = 160, my = 90, mL = false, mR = false, mClick = false, mUsed = 0, wheel = 0;
  const kd = (...c: string[]): boolean => c.some((k: string) => !!keys[k]);
  // ---------- táctil: solo en celular/tableta (puntero grueso o primer toque); nunca en escritorio ----------
  const mq = (q: string): boolean => { try { return window.matchMedia(q).matches; } catch (err) { return false; } };
  let touchOn = mq("(pointer: coarse)") || (navigator.maxTouchPoints > 0 && !mq("(pointer: fine)"));
  let cssW = 320, cssH = 180;
  const tJ = { on: false, id: -1, bx: 0, by: 0, x: 0, y: 0 };
  const tDown: Record<string, { p: number; k: string }> = {};
  const pr = (...c: string[]): boolean => c.some((k: string) => !!hit[k]);
  const confirmP = (): boolean => pr("Enter", "NumpadEnter", "Space", "KeyE");
  // jugador
  const P = { x: 0, y: 0, fx: 1, fy: 0, wpn: 0, cd: 0, ammo: 8, ammoT: 0, dash: 0, dashCd: 0, ddx: 1, ddy: 0, inv: 0, sh: false, shW: false, shT: 0, sta: 100, blow: false, anim: 0, moving: false, speedT: 0, orb: 0, orbA: 0, eatCd: 0, slash: 0, slA: 0, ab: [0, 0], vx: 0, vy: 0, gr: true, coy: 0, jb: 0, dry: -9, sh3: 0, shRg: 0, pal: 0, palMax: 1, lock: -9 };
  // mundo top-down
  let M = new Uint8Array(1), MW = 1, MH = 1, mapC = mk(1, 1), miniC = mk(1, 1), lc: LC = LCF.tut, reg = 0;
  let cans: Can[] = [], ents: Ent[] = [], projs: Proj[] = [], feas: Fea[] = [], parts: Part[] = [], flos: Flo[] = [], tels: Tel[] = [], npcs: Npc[] = [], fols: Fol[] = [], flys: Fly[] = [], picks: { x: number; y: number; t: number }[] = [];
  let harvested: number[] = [];
  let exitX = 0, exitY = 0, exitOpen = false, spawnT = 0, camX = 0, camY = 0, doneT = -1, bossDead = false;
  let tutStep = 0, tutMoved = 0, tutBlocks = 0, tutSwap = false, tutT = 0, tutTot = 0, tutPalmId = -1; const codexLater: string[] = []; let doveX = 0, doveY = 0;
  const lightC = mk(W, H), lg = g2(lightC);
  // mecánicas por nivel: troncos del río, losas, jaulas, sombra perseguidora, luciérnagas, islas del hoacín, zonas
  let logs: { x: number; y: number; h: number; vy: number; c: boolean }[] = [], cages: { x: number; y: number; t: number; cd: number }[] = [], isl: number[][] = [];
  let slabT = new Float32Array(1), slabS = new Float32Array(1), trapT = 0, fallT = 0, lastSafe = [0, 0], rvY0 = 0, rvY1 = 0, pIsl = false, islTip = false;
  let chs = { x: 0, y: 0, on: false, t: 0, hc: 0, st: 0 }, ffs: { x: number; y: number; t: number; k: number }[] = [], ffT = 0, flow = new Int16Array(1), flowTg = -1;
  let zones: { x: number; y: number; r: number; n: string; seen: boolean }[] = [], zoneS = "", zoneT = 0;
  // cueva / cascada: estalactitas y rocas que caen (k 0/1, con sombra de aviso), gotas (k 2), hongos que brillan
  let rks: { x: number; y: number; t: number; k: number; hit: boolean }[] = [], rkT = 3, rrT = 0, cfun: { x: number; y: number; k: number }[] = [];
  const CQ = { x0: 14, x1: 27, y0: 14, y1: 33, c0: 22, c1: 23 };
  const cascZone = (ty: number): boolean => ty >= 10 && ty <= 47;
  // puzzle (ojo de piedra + paso secreto sellado), atajo con palanca y arena que se cierra
  let sw: { x: number; y: number; i: number; on: boolean } | null = null, secG: number[] = [], secOpen = 1, scG: number[] = [], scOpen = 1, scLever: number[] = [];
  let arena = { x: 0, y: 0, r: 0, st: 0, tiles: [] as number[], orig: [] as number[], wave: [] as Ent[], pend: [] as { x: number; y: number; t: number }[] };
  // escena lateral
  let iw: IW = { hp: 1, max: 1, ph: 1, st: "idle", t: 0, dur: 1, atk: "", arm: 0, arm2: 0, lean: 0, mouth: 0, fl: 0, stun: 0, deadT: 0, last: "", inv: 0, rage: 0, q: [], trans: 0, hurt: 0 };
  // posición de Iwia: alterna entre adelante (230) y atrás (262); se mueve suave entre ataques
  let iwPos = IWX, iwTgt = IWX, iwN = 0, bar2T = 0;
  const iwFoot = (): number => iwPos;
  const iwHX = (): number => iwFoot();
  const iwHY = (): number => GR - 128;
  const iwBX = (): number => iwFoot() + 2;
  const iwBY = (): number => GR - 48;
  const iwBRX = (): number => 44;
  const iwBRY = (): number => 50;
  let shocks: { x: number; vx: number }[] = [], rocks: Rock[] = [], sweeps: { x: number; vx: number; life: number }[] = [], marks: { x: number; y: number; t: number; max: number }[] = [], falls: { x: number; y: number; vy: number }[] = [], asts: Ast[] = [], orbs: { x: number; y: number; vx: number; vy: number; hp: number; t: number }[] = [];
  let astT = 5, sun = 0, sunT = 0, sunTick = 0, sunReady = false, astFirst = true, sideBg = mk(1, 1);
  const PLAT = [{ x: 14, y: 128, w: 58 }, { x: 84, y: 102, w: 58 }, { x: 150, y: 130, w: 44 }];
  // cinemáticas
  let cine: Shot[] = [], cineI = 0, cineT = 0, lineI = 0, lineT = 0, cineId = "";
  let amuFly = -1, amuDone = false, amuFlash = 0;
  const amuTrail: { x: number; y: number; a: number }[] = [];
  // diálogo
  interface Dlg { L: Line[]; i: number; t: number; sel: number; onCh: (c: number) => Line[]; end: () => void; auto: boolean; lk: number }
  let dlg: Dlg | null = null, rdG = 0;
  // campamento
  let campLock = 0, campAuto = 0, campGo = 0, campSel = 0, campNext = 0, offers: { id: string; c: number }[] = [], bought: string[] = [];
  let campNew: Sp[] = [], trail: number[][] = [], chestSeen = false;

  function say(s: string, d?: number): void { banner = s; bannerT = scene === "top" ? Math.min(d || 2.6, 3.2) : d || 2.6; }
  // cola de avisos: si hay un aviso a la vista, el nuevo sale cuando termine
  const sayQs: [string, number][] = [];
  function sayQ(s: string, d: number): void { if (bannerT > 0.05) sayQs.push([s, d]); else say(s, d); }
  // en táctil: texto con nombres de botones y el botón del que se habla resaltado en pantalla
  const T = (k: string, t: string): string => (touchOn ? t : k);
  let hlB = "", hlT = 0;
  function hl(id: string, d?: number): void { hlB = id; hlT = d || 3.5; }
  function sayB(k: string, t: string, id: string, d?: number): void { say(T(k, t), d); if (touchOn) hl(id, d); }
  // dones de las aves (permanentes y acumulativos)
  const has = (s: Sp): boolean => R.birds.indexOf(s) >= 0;
  const amu = (): boolean => R.flags.indexOf("amuleto") >= 0;
  const birdCount = (): number => R.birds.length + (amu() ? 1 : 0);
  const atkM = (): number => (has("carpintero") ? 0.65 : 1);
  // RACHA (crítico acumulativo, invento del juego): cada golpe tuyo que acierta sin que te hieran suma 1 (máx. 10).
  // Cada punto: +3% de probabilidad de crítico y +0.1 al multiplicador (x2 con 0, x3 con 10). Si recibes daño, vuelve a 0.
  let racha = 0;
  const critCh = (): number => Math.min(0.6, R.crit + 0.03 * racha);
  const critMul = (): number => 2 + 0.1 * racha;
  function rachaUp(): void {
    if (racha >= 10) return; racha++;
    if (racha === 5 || racha === 10) flo(P.x, P.y - 40, racha === 10 ? "¡Racha máxima! x3" : "¡Racha x5!", "#ffb21a");
    if (racha >= 3 && R.flags.indexOf("tipRacha") < 0) { R.flags.push("tipRacha"); say("¡Racha! Golpes seguidos sin recibir daño suben tu crítico", 3.2); }
  }
  function rachaReset(): void { if (racha >= 3) flo(P.x, P.y - 46, "Racha perdida", "#c9b48c"); racha = 0; }
  function rachaHud(x: number, y: number): void {
    const c = racha === 0 ? "#8a7a60" : racha < 5 ? "#ffd27a" : racha < 10 ? "#ffb21a" : Math.floor(sT * 6) % 2 ? "#ff6a2a" : "#ffd21a";
    frameBox(x, y, 84, 12); rect(x + 4, y + 5, 5, 1, c); rect(x + 6, y + 3, 1, 5, c); rect(x + 5, y + 4, 3, 3, c);
    tx(`Racha ${racha} · crít ${Math.round(critCh() * 100)}%`, x + 46, y + 2, c, 8, 1);
  }
  const manRel = (): boolean => { const k = STAGES[stageI].k; return k === "lvl" || k === "mini"; };
  const spdM = (): number => (has("vencejo") ? 1.2 : 1) * (has("hoacin") ? 1.08 : 1);
  function grant(r: Run, s: Sp): void { if (r.birds.indexOf(s) >= 0) return; r.birds.push(s); if (s === "tucan") r.dmg += 0.25; }
  function burst(x: number, y: number, n: number, c: string, sp: number, gr?: number): void { for (let i = 0; i < n && parts.length < 400; i++) { const a = rnd(0, 6.283), v = rnd(sp * 0.3, sp), lf = rnd(0.3, 0.7); parts.push({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, life: lf, max: lf, c, s: Math.random() < 0.5 ? 1 : 2, gr: gr || 0 }); } }
  function flo(x: number, y: number, s: string, c: string): void { if (flos.length < 60) flos.push({ x: x + rnd(-3, 3), y, t: 0.8, s, c }); }
  function codex(k: string): void { if (R.seen.indexOf(k) >= 0) return; R.seen.push(k); if (STAGES[stageI].id === "tut") codexLater.push(k); else codexQ.push(k); }
  function openDlg(L: Line[], end: () => void, onCh?: (c: number) => Line[], auto?: boolean): void { dlg = { L: L.slice(), i: 0, t: 0, sel: 0, onCh: onCh || ((): Line[] => []), end, auto: !!auto, lk: -1 }; ov = "dialog"; }
  function gainExp(n: number): void { R.exp += n; while (R.exp >= nextExp()) { R.exp -= nextExp(); R.lvl++; R.maxHp += 4; R.hp = Math.min(R.maxHp, R.hp + 15); pendLv++; } }
  function applyPerk(id: string): void {
    R.pk[id] = (R.pk[id] || 0) + 1;
    if (id === "hp") { R.maxHp += 20; R.hp += 20; } else if (id === "dmg") R.dmg += 0.12; else if (id === "crit") R.crit += 0.06; else if (id === "pierce") R.pierce++;
    else if (id === "poison") { R.poison++; codex("flechas"); } else if (id === "bleed") R.bleed = 1; else if (id === "burn") R.burn = 1; else if (id === "ammo") { R.ammoMax += 3; P.ammo += 3; }
    else if (id === "dash") R.dashMul *= 0.8; else if (id === "bird") R.birdDmg += 0.5; else if (id === "shield") R.shield += 0.6;
  }
  function perkName(id: string): string { const p = PERKS.find((q: { id: string }) => q.id === id); return p ? p.n : id; }
  function openLvlUp(): void {
    const pool = PERKS.filter((p: { id: string; max: number }) => pk(p.id) < p.max && (p.id !== "dash" || has("ermitano")) && (p.id !== "bird" || has("halcon"))).map((p: { id: string }) => p.id);
    lvOpts = []; while (lvOpts.length < 3 && pool.length) { const i = Math.floor(Math.random() * pool.length); lvOpts.push(pool[i]); pool.splice(i, 1); }
    ov = "lvlup"; tone(523, 0.15, "triangle", 0.05, 0); tone(784, 0.25, "triangle", 0.05, 0, 0.12);
  }
  function preset(i: number): Run {
    const r = newRun(); let lv = 0;
    for (let k = 0; k < i; k++) { const s = STAGES[k]; if (s.k === "lvl" || s.k === "mini" || s.k === "tut") lv++; }
    r.revived = Math.max(0, lv * 3 - 2);
    r.lvl = 1 + Math.floor(lv * 1.2); r.maxHp = 100 + (r.lvl - 1) * 4 + (lv >= 4 ? 20 : 0); r.hp = r.maxHp; r.dmg = 1 + (lv >= 3 ? 0.12 : 0) + (lv >= 6 ? 0.24 : 0); r.cht = 2 + lv;
    if (lv >= 3) { r.poison = 1; r.pk.poison = 1; r.seen.push("flechas"); }
    if (lv >= 5) { r.pierce = 1; r.pk.pierce = 1; }
    if (lv >= 1) r.seen.push("nanki", "tantar");
    if (lv >= 2) r.seen.push("chonta");
    for (let k = 0; k < i; k++) for (const s of STAGES[k].sp || []) grant(r, s);
    if (i > 2) { r.flags.push("amuleto"); r.dove = 3; }
    if (i > 3) r.seen.push("paloma", "aves");
    return r;
  }

  // ---------- flujo de etapas (checkpoint al inicio de cada etapa) ----------
  function goStage(i: number): void { ck = clone(R); startStage(i); }
  function startStage(i: number): void {
    stageI = i; const st = STAGES[i]; ov = ""; dlg = null; codexQ.length = 0; banner = ""; bannerT = 0; sayQs.length = 0;
    // paso 6 del tutorial sin comer: al entrar al Nivel 1, Etsa empieza con la vida llena
    if (st.id === "b1" && R.flags.indexOf("tutFull") >= 0) { R.hp = R.maxHp; R.flags = R.flags.filter((f: string) => f !== "tutFull"); } if (st.k !== "cine" && st.id !== "tut" && codexLater.length) { codexQ.push(...codexLater); codexLater.length = 0; }
    if (st.k === "cine") startCine(st.id);
    else if (st.k === "boss") startSide();
    else loadLevel(st);
  }
  function restartStage(): void { R = clone(ck); startStage(stageI); }
  function completeStage(): void {
    const st = STAGES[stageI];
    if (st.id === "tut") { if (R.seen.indexOf("chonta") < 0) R.seen.push("chonta"); for (let i = codexLater.length - 1; i >= 0; i--) if (codexLater[i] === "chonta") codexLater.splice(i, 1); }
    if (st.k === "lvl" || st.k === "mini") { campNew = (st.sp || []).filter((s: Sp) => !has(s) || R.flags.indexOf("mg_" + s) >= 0); R.flags = R.flags.filter((f: string) => f.indexOf("mg_") !== 0); for (const s of campNew) grant(R, s); thanks(campNew); scene = "camp"; sT = 0; campNext = stageI + 1; campSel = 0; bought = []; R.hp = Math.min(R.maxHp, R.hp + R.maxHp * 0.4); const pool = SHOP.filter((s: { id: string }) => { const p = PERKS.find((q: { id: string }) => q.id === s.id); return !!p && pk(s.id) < p.max; }); offers = []; let k = stageI; while (offers.length < 2 && pool.length) { const j = k % pool.length; offers.push(pool[j]); pool.splice(j, 1); k += 3; }
      // ágil: si hay aves nuevas, la selección empieza en la primera mejora pagable; si no (visitas posteriores, p. ej. a2/a3), en «Continuar»
      // y auto-salida a los 4 s si no interactúa. Sin novedades ni nada que comprar, se sigue directo.
      campLock = 0.45; campGo = 0;
      const fa = offers.findIndex((o: { id: string; c: number }) => R.cht >= o.c);
      if (!campNew.length) { campSel = offers.length; campAuto = 4; } else { campSel = fa >= 0 ? fa : offers.length; campAuto = 0; }
      if (!campNew.length && fa < 0) { goStage(campNext); return; }
      return; }
    if (stageI + 1 < STAGES.length) goStage(stageI + 1); else { scene = "credits"; sT = 0; }
  }
  function startCine(id: string): void { scene = "cine"; cineId = id; cine = CINE[id]; cineI = 0; cineT = 0; lineI = 0; lineT = 0; sT = 0; amuFly = -1; amuDone = false; amuFlash = 0; amuTrail.length = 0; }
  function isAmuLine(): boolean {
    const ln = cine[cineI] && cine[cineI].L[lineI];
    return cineId === "c3" && !!ln && ln.t.indexOf("Lleva este amuleto") === 0;
  }
  function isAfterAmuLine(): boolean {
    if (cineId !== "c3") return false;
    for (let i = 0; i <= cineI && i < cine.length; i++) {
      const L = cine[i].L || [];
      const last = i === cineI ? lineI : L.length - 1;
      for (let j = 0; j <= last && j < L.length; j++) if (L[j].t.indexOf("Lleva este amuleto") === 0 && (i < cineI || j < lineI)) return true;
    }
    return false;
  }
  function amuFinish(playFx: boolean): void {
    const first = !amuDone;
    amuFly = 2;
    if (!amu()) { R.flags.push("amuleto"); if (R.dove < 3) R.dove = 3; }
    amuDone = true;
    amuTrail.length = 0;
    if (playFx && first) {
      amuFlash = 0.4;
      tone(784, 0.08, "sine", 0.05, 0);
      tone(1046, 0.14, "sine", 0.045, 200, 0.06);
      tone(1318, 0.12, "triangle", 0.03, 0, 0.12);
    }
  }
  function syncAmuCine(): void {
    if (isAfterAmuLine()) amuFinish(false);
    else if (isAmuLine()) amuFly = amuDone ? 2 : -1;
    else { amuFly = -1; amuTrail.length = 0; amuFlash = 0; }
  }
  function doveNeckPt(): number[] {
    const sh = cine[cineI], t = cineT + cineI * 7;
    const X = sh.dove ? sh.dove[0] : 236, Y = (sh.dove ? sh.dove[1] : 86) + Math.sin(t * 2) * 2;
    return [X - 3, Y - 8];
  }
  function etsaChestPt(): number[] {
    const sh = cine[cineI], loc = etsaAmuLocal(sh.etsa ? sh.etsa[2] : 0);
    return [(sh.etsa ? sh.etsa[0] : 86) + loc.px, (sh.etsa ? sh.etsa[1] : 126) + loc.py];
  }
  function amuArcPt(p: number): number[] {
    const t = p * p * (3 - 2 * p), a = doveNeckPt(), b = etsaChestPt();
    const mx = (a[0] + b[0]) / 2, my = Math.min(a[1], b[1]) - 42;
    const u = 1 - t;
    return [u * u * a[0] + 2 * u * t * mx + t * t * b[0], u * u * a[1] + 2 * u * t * my + t * t * b[1]];
  }
  function endCine(): void {
    rdG = 0.25; mL = false;
    if (cineId === "end") { scene = "credits"; sT = 0; tone(523, 0.6, "triangle", 0.04, 0); return; }
    if (cineId === "c3" && !amu()) { R.flags.push("amuleto"); R.dove = 3; }
    completeStage();
  }

  // ---------- mapa top-down ----------
  let passLog = false; // durante el dash, los troncos bajos (21) no frenan a Etsa
  const solidT = (t: number): boolean => t === 3 || t === 4 || t === 6 || t === 14 || t === 15 || t === 17 || t === 19 || (t === 21 && !passLog);
  function solidAt(x: number, y: number): boolean { const tx2 = Math.floor(x / TS), ty2 = Math.floor(y / TS); if (tx2 < 0 || ty2 < 0 || tx2 >= MW || ty2 >= MH) return true; return solidT(M[ty2 * MW + tx2]); }
  const tileAt = (x: number, y: number): number => { const tx2 = Math.floor(x / TS), ty2 = Math.floor(y / TS); return tx2 < 0 || ty2 < 0 || tx2 >= MW || ty2 >= MH ? 3 : M[ty2 * MW + tx2]; };
  const boxHit = (x: number, y: number, r: number): boolean => solidAt(x - r, y - r) || solidAt(x + r, y - r) || solidAt(x - r, y + r) || solidAt(x + r, y + r);
  function moveC(o: { x: number; y: number }, dx: number, dy: number, r: number): boolean { let b = false; if (!boxHit(o.x + dx, o.y, r)) o.x += dx; else b = true; if (!boxHit(o.x, o.y + dy, r)) o.y += dy; else b = true; return b; }
  function genMap(st: Stage): { start: number[]; fp: number[][]; exit: number[]; npc: number[] } {
    MW = lc.w; MH = lc.h; M = new Uint8Array(MW * MH); seed = lc.seed;
    const tut = st.id === "tut", mini = st.id === "mini";
    const set = (x: number, y: number, v: number): void => { if (x >= 0 && y >= 0 && x < MW && y < MH) M[y * MW + x] = v; };
    const get = (x: number, y: number): number => (x >= 0 && y >= 0 && x < MW && y < MH ? M[y * MW + x] : 3);
    for (let y = 0; y < MH; y++) for (let x = 0; x < MW; x++) if (x < 2 || y < 2 || x >= MW - 2 || y >= MH - 2) set(x, y, reg && sr() < 0.3 ? 4 : 3);
    if (lc.river) for (let x = 2; x < MW - 2; x++) { const ry = Math.floor(MH * 0.5 + Math.sin(x * 0.2 + lc.seed) * MH * 0.2); for (let k = -1; k <= 1; k++) if (ry + k > 1 && ry + k < MH - 2) set(x, ry + k, 2); }
    const nC = mini ? 8 : tut ? 0 : (MW * MH) / 30;
    for (let i = 0; i < nC; i++) { const cx = Math.floor(sra(2, MW - 2)), cy = Math.floor(sra(2, MH - 2)), r = sr() < 0.5 ? 0 : 1; for (let dy = -r; dy <= r; dy++) for (let dx = -r; dx <= r; dx++) if (get(cx + dx, cy + dy) === 0 && sr() < 0.8) set(cx + dx, cy + dy, (reg || mini) && sr() < 0.4 ? 4 : 3); }
    for (let y = 2; y < MH - 2; y++) for (let x = 2; x < MW - 2; x++) if (get(x, y) === 0) { const v = sr(); if (v < 0.07) set(x, y, 5); else if (v < 0.11) set(x, y, 7); }
    if (!mini && !tut) for (let i = 0; i < 5; i++) { const x = Math.floor(sra(3, MW - 3)), y = Math.floor(sra(3, MH - 3)); if (get(x, y) === 0 || get(x, y) === 5) set(x, y, 6); }
    const start = [3, tut ? 6 : Math.floor(MH / 2)], fp: number[][] = [];
    for (let i = 0; i < lc.n; i++) fp.push([Math.floor(MW * (0.28 + (i * 0.56) / Math.max(1, lc.n - 1))), Math.floor(sra(3, MH - 4))]);
    const exit = [MW - 4, Math.floor(sra(3, MH - 4))];
    const npc = lc.npc ? [Math.floor(MW * 0.42), Math.floor(sra(4, MH - 5))] : [0, 0];
    const carve = (a: number[], b: number[]): void => {
      let x = a[0], y = a[1], guard = 0;
      while ((x !== b[0] || y !== b[1]) && guard++ < 999) {
        if ((sr() < 0.6 && x !== b[0]) || y === b[1]) x += Math.sign(b[0] - x); else y += Math.sign(b[1] - y);
        for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) if (solidT(get(x + dx, y + dy)) && x + dx > 1 && y + dy > 1 && x + dx < MW - 2 && y + dy < MH - 2) set(x + dx, y + dy, 0);
        if (get(x, y) !== 2) set(x, y, 1);
      }
    };
    const way = [start].concat(fp); if (lc.npc) way.splice(2, 0, npc); way.push(exit);
    if (tut) { way.length = 0; way.push(start, [MW - 4, start[1]]); }
    for (let i = 0; i < way.length - 1; i++) carve(way[i], way[i + 1]);
    const clear = (p: number[], r: number): void => { for (let dy = -r; dy <= r; dy++) for (let dx = -r; dx <= r; dx++) { const x = p[0] + dx, y = p[1] + dy; if (x > 1 && y > 1 && x < MW - 2 && y < MH - 2 && get(x, y) !== 1 && get(x, y) !== 2) set(x, y, 0); } };
    clear(start, 2); for (const p of fp) clear(p, 2); clear(exit, 2); if (lc.npc) clear(npc, 2);
    if (mini) for (let y = 3; y < MH - 3; y++) for (let x = 3; x < MW - 3; x++) if (solidT(get(x, y)) && Math.hypot(x - MW / 2, y - MH / 2) < 6) set(x, y, 0);
    return { start, fp, exit, npc };
  }
  // casillas extra: 8 río (se cae), 9 vacío del ceibo (se cae), 10 lodo (frena), 11 losa que se hunde, 12 rama/madera, 13 isla u hojas
  const fallTile = (x: number, y: number): boolean => { const t = tileAt(x, y); if (t === 8 || t === 9) return true; if (t === 11) { const i = Math.floor(y / TS) * MW + Math.floor(x / TS); return slabS[i] > 0; } return false; };
  function moveE(o: { x: number; y: number }, dx: number, dy: number, r: number): boolean { const bad = (x: number, y: number): boolean => boxHit(x, y, r) || fallTile(x, y); let b = false; if (!bad(o.x + dx, o.y)) o.x += dx; else b = true; if (!bad(o.x, o.y + dy)) o.y += dy; else b = true; return b; }
  function genLevel(st: Stage): { start: number[]; fp: number[][]; exit: number[]; npc: number[] } {
    const L = LV[st.id]; MW = L.w; MH = L.h; M = new Uint8Array(MW * MH); seed = lc.seed;
    const set = (x: number, y: number, v: number): void => { if (x >= 0 && y >= 0 && x < MW && y < MH) M[y * MW + x] = v; };
    const get = (x: number, y: number): number => (x >= 0 && y >= 0 && x < MW && y < MH ? M[y * MW + x] : 3);
    const inside = (x: number, y: number): boolean => x > 1 && y > 1 && x < MW - 2 && y < MH - 2;
    const m = L.m, base = m === "ceibo" ? 9 : m === "pantano" ? 10 : m === "cueva" ? 4 : 3, path = m === "ceibo" ? 12 : m === "pantano" ? 10 : 1, room = m === "ceibo" || m === "pantano" ? 13 : 0;
    for (let y = 0; y < MH; y++) for (let x = 0; x < MW; x++) {
      if (!inside(x, y)) set(x, y, m === "ceibo" ? 9 : m === "cueva" ? 4 : reg && sr() < 0.3 ? 4 : 3);
      else if (base === 3) set(x, y, reg && sr() < 0.3 ? 4 : 3);
      else if (m === "pantano" && sr() < 0.12) set(x, y, 3);
      else set(x, y, base);
    }
    const carve = (a: number[], b: number[], w: number): void => {
      let x = a[0], y = a[1], guard = 0; const lo = -Math.floor((w - 1) / 2), hi = lo + w - 1;
      const paint = (): void => { for (let dy = lo; dy <= hi; dy++) for (let dx = lo; dx <= hi; dx++) if (inside(x + dx, y + dy)) set(x + dx, y + dy, path); };
      paint();
      while ((x !== b[0] || y !== b[1]) && guard++ < 999) {
        const ddx = b[0] - x, ddy = b[1] - y;
        if (m === "ceibo" && w >= 3) { if (ddx) x += Math.sign(ddx); if (ddy && (Math.abs(ddy) >= Math.abs(ddx) || sr() < 0.5)) y += Math.sign(ddy); }
        else if ((sr() < 0.6 && ddx) || !ddy) x += Math.sign(ddx); else y += Math.sign(ddy);
        paint();
      }
    };
    const P2 = (i: number): number[] => [Math.round(L.r[i][0]), Math.round(L.r[i][1])];
    for (const k of L.k) carve(P2(k[0]), P2(k[1]), k[2]);
    for (const r of L.r) { const rr = Math.ceil(r[2]); for (let dy = -rr; dy <= rr; dy++) for (let dx = -rr; dx <= rr; dx++) if (dx * dx + dy * dy <= r[2] * r[2] && inside(r[0] + dx, r[1] + dy)) set(r[0] + dx, r[1] + dy, room); }
    if (m !== "ceibo") {
      for (let y = 2; y < MH - 2; y++) for (let x = 2; x < MW - 2; x++) if (get(x, y) === 0) { const v = sr(); if (v < 0.07) set(x, y, 5); else if (v < 0.11) set(x, y, 7); }
      L.r.forEach((r: number[], i: number) => { if (r[2] >= 2.5 && i !== 0 && L.f.indexOf(i) < 0 && i !== L.ex && i !== L.npc) { const x = r[0] + Math.round(r[2]) - 1, y = r[1] - Math.round(r[2]) + 1; if (inside(x, y)) set(x, y, 6); } });
    }
    if (m === "rio" && L.rv) for (const rv of L.rv) for (let y = 2; y < MH - 2; y++) for (let x = rv[0]; x <= rv[1]; x++) set(x, y, 8);
    if (m === "rio" && L.rv) for (const rv of L.rv) for (let y = 3; y < MH - 3; y++) for (const x of [rv[0] - 3, rv[0] - 2, rv[0] - 1, rv[1] + 1, rv[1] + 2, rv[1] + 3]) { const t = get(x, y); if (t === 3 || t === 4 || t === 6) set(x, y, 0); }
    if (st.id === "b1") { const cands = [[3, 5], [3, 6], [3, 8], [4, 5], [2, 6]]; for (let i = 0; i < cands.length; i++) { const x = cands[i][0], y = cands[i][1], t = get(x, y); if (inside(x, y) && t !== 8 && t !== 9 && !solidT(t) && !(x === 5 && y === 7)) { set(x, y, 6); break; } } }
    if (m === "trampas") for (let y = 2; y < MH - 2; y++) for (let x = 2; x < MW - 2; x++) if (get(x, y) === 1 && (x + y) % 3 !== 0) set(x, y, 11);
    if (m === "cueva") {
      // paredes irregulares: se erosiona el borde de la roca y se dejan pilares (estalagmitas) en las salas
      const fl = (x: number, y: number): boolean => x >= 0 && y >= 0 && x < MW && y < MH && !solidT(M[y * MW + x]);
      for (let pass = 0; pass < 2; pass++) {
        const add: number[] = [];
        for (let y = 3; y < MH - 3; y++) for (let x = 3; x < MW - 3; x++) {
          if (get(x, y) !== 4) continue;
          let n = 0; if (fl(x + 1, y)) n++; if (fl(x - 1, y)) n++; if (fl(x, y + 1)) n++; if (fl(x, y - 1)) n++;
          if (n >= 1 && sr() < (pass ? 0.1 : 0.2)) add.push(y * MW + x);
        }
        for (const i of add) M[i] = 0;
      }
      L.r.forEach((r: number[], i: number) => {
        if (i === 0 || i === L.ex || i === L.npc || L.f.indexOf(i) >= 0 || i === L.sec[1]) return;
        for (let y = Math.floor(r[1] - r[2]); y <= Math.ceil(r[1] + r[2]); y++) for (let x = Math.floor(r[0] - r[2]); x <= Math.ceil(r[0] + r[2]); x++) {
          const d = Math.hypot(x - r[0], y - r[1]);
          if (d < 1.3 || d > r[2] - 0.5 || get(x, y) !== 0 || sr() > 0.22) continue;
          let ok = true; for (let dy = -1; dy <= 1 && ok; dy++) for (let dx = -1; dx <= 1; dx++) if (!fl(x + dx, y + dy)) { ok = false; break; }
          if (ok) set(x, y, 4);
        }
      });
    }
    if (m === "cascada") {
      const solidG = (x: number, y: number): boolean => solidT(get(x, y));
      const rc = (x0: number, y0: number, x1: number, y1: number, v: number): void => { for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) set(x, y, v); };
      for (let y = 2; y < MH - 2; y++) for (let x = 2; x < MW - 2; x++) if (get(x, y) === 6) set(x, y, 0);
      // acantilado de roca alrededor de la cascada (la selva queda arriba y abajo)
      for (let y = 10; y <= 47; y++) for (let x = 0; x < MW; x++) if (get(x, y) === 3) set(x, y, 4);
      // remanso (agua que se cae) y río sobre la cascada: solo sobre casillas sólidas, para respetar salas y senderos
      for (let y = 34; y <= 47; y++) for (let x = 3; x <= MW - 4; x++) if (solidG(x, y)) set(x, y, 8);
      for (let y = 11; y <= 13; y++) for (let x = CQ.x0 - 1; x <= CQ.x1 + 1; x++) if (solidG(x, y)) set(x, y, 8);
      for (let y = 48; y <= 49; y++) for (let x = 3; x <= MW - 4; x++) if (solidG(x, y)) set(x, y, 0);
      // cortina de agua (17, sólida) con un pasillo mojado detrás (18)
      for (let y = CQ.y0; y <= CQ.y1; y++) for (let x = CQ.x0; x <= CQ.x1; x++) set(x, y, y >= CQ.c0 && y <= CQ.c1 ? 18 : 17);
      for (let y = CQ.c0; y <= CQ.c1; y++) for (const x of [CQ.x0 - 2, CQ.x0 - 1, CQ.x1 + 1, CQ.x1 + 2]) if (solidG(x, y)) set(x, y, 1);
      // piedras para cruzar el remanso: losas que se hunden si te quedas (11) y rocas firmes (1)
      rc(22, 45, 23, 47, 11); rc(20, 43, 23, 44, 1); rc(19, 39, 20, 42, 11); rc(14, 37, 19, 38, 1);
    }
    // atajo: túnel o puente que solo se abre con la palanca del lado lejano
    scG = []; scLever = []; sw = null; secG = [];
    if (L.sc) {
      const c = L.sc, open = m === "ceibo" ? 12 : 1; scOpen = m === "rio" || m === "ceibo" ? 12 : 1;
      for (let y = c[1]; y <= c[3]; y++) for (let x = c[0]; x <= c[2]; x++) {
        if (!inside(x, y)) continue; const gate = x >= c[4] && x <= c[6] && y >= c[5] && y <= c[7];
        if (gate) { scG.push(y * MW + x); set(x, y, m === "rio" ? 8 : m === "ceibo" ? 9 : 14); } else if (get(x, y) !== 8) set(x, y, open);
      }
      scLever = [c[8] * TS + 8, c[9] * TS + 8];
    }
    // objetivo extra sellado: espinas alrededor de su sala hasta que aciertes al ojo de piedra con un dardo
    {
      const r = L.r[L.sec[1]], walk = (t: number): boolean => !solidT(t) && t !== 8 && t !== 9;
      secOpen = m === "ceibo" ? 12 : m === "pantano" ? 10 : 1;
      for (let y = 2; y < MH - 2; y++) for (let x = 2; x < MW - 2; x++) { const d = Math.hypot(x - r[0], y - r[1]); if (d > r[2] + 0.3 && d <= r[2] + 1.3 && walk(get(x, y))) { set(x, y, 14); secG.push(y * MW + x); } }
      if (m !== "ceibo" && m !== "pantano") for (let y = 2; y < MH - 2; y++) for (let x = 2; x < MW - 2; x++) { const d = Math.hypot(x - r[0], y - r[1]); if (d > r[2] + 1.3 && d <= r[2] + 2.3 && get(x, y) === 1) set(x, y, 16); }
      let gx = r[0], gy = r[1]; if (secG.length) { gx = 0; gy = 0; for (const i of secG) { gx += i % MW; gy += Math.floor(i / MW); } gx /= secG.length; gy /= secG.length; }
      let best = -1, bd = 1e9;
      for (let y = 2; y < MH - 2; y++) for (let x = 2; x < MW - 2; x++) {
        const t = get(x, y); if (!(t === 3 || t === 4 || t === 9)) continue;
        const d = Math.hypot(x - gx, y - gy), dr = Math.hypot(x - r[0], y - r[1]); if (d < 2.5 || d > 7 || dr < r[2] + 2) continue;
        let nb = 0; for (const q of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const tt = get(x + q[0], y + q[1]); if (walk(tt) && tt !== 14 && tt !== 11) nb++; }
        if (nb && Math.abs(d - 4) < bd) { bd = Math.abs(d - 4); best = y * MW + x; }
      }
      if (best >= 0) { M[best] = 15; sw = { x: (best % MW) * TS + 8, y: Math.floor(best / MW) * TS + 8, i: best, on: false }; for (const d of [-1, 1, -MW, MW]) if (M[best + d] === 11) M[best + d] = 1; }
      else for (const i of secG) M[i] = secOpen;
    }
    return { start: P2(0), fp: L.f.map((i: number) => P2(i)), exit: P2(L.ex), npc: L.npc !== undefined ? P2(L.npc) : [0, 0] };
  }
  const GRASS = [["#1f4a26", "#22512a", "#26582e"], ["#1d3d33", "#20443a", "#244a3e"]];
  const wallAt = (x: number, y: number): boolean => { if (x < 0 || y < 0 || x >= MW || y >= MH) return true; const v = M[y * MW + x]; return v === 4 || v === 3 || v === 17; };
  const CAVEP = ["#3e3631", "#34302b", "#56493f", "#6e6054", "#3a322c", "#a08e78"];
  const CASCP = ["#3a4850", "#2c383e", "#4c5c66", "#5a6c78", "#34424a", "#8aa4b0"];
  function rockWall(mg: CanvasRenderingContext2D, x: number, y: number, tx2: number, ty: number, p: string[]): void {
    const fS = !wallAt(tx2, ty + 1), fN = !wallAt(tx2, ty - 1), fW = !wallAt(tx2 - 1, ty), fE = !wallAt(tx2 + 1, ty);
    mg.fillStyle = fS || fN || fW || fE ? p[0] : p[1]; mg.fillRect(x, y, TS, TS);
    for (let i = 0; i < 7; i++) { mg.fillStyle = sr() < 0.5 ? p[1] : p[2]; mg.fillRect(x + Math.floor(sr() * 13), y + Math.floor(sr() * 13), 2 + Math.floor(sr() * 3), 1 + Math.floor(sr() * 2)); }
    if (fS) {
      mg.fillStyle = p[3]; mg.fillRect(x, y + 7, TS, 9);
      for (let k = 0; k < 4; k++) { mg.fillStyle = p[4]; mg.fillRect(x + 1 + k * 4 + Math.floor(sr() * 2), y + 8, 1, 6 + Math.floor(sr() * 3)); }
      mg.fillStyle = p[5]; mg.fillRect(x, y + 7, TS, 1); mg.fillStyle = p[4]; mg.fillRect(x, y + 15, TS, 1);
    }
    if (fN) { mg.fillStyle = p[5]; mg.fillRect(x, y, TS, 1); }
    if (fW) { mg.fillStyle = p[2]; mg.fillRect(x, y, 1, TS); }
    if (fE) { mg.fillStyle = p[1]; mg.fillRect(x + TS - 1, y, 1, TS); }
  }
  function floorAO(mg: CanvasRenderingContext2D, x: number, y: number, tx2: number, ty: number, tips: boolean): void {
    if (wallAt(tx2, ty - 1)) {
      mg.fillStyle = "rgba(0,0,0,0.38)"; mg.fillRect(x, y, TS, 5); mg.fillStyle = "rgba(0,0,0,0.2)"; mg.fillRect(x, y + 5, TS, 3);
      if (tips) for (let k = 0; k < 2; k++) {
        const sx = x + 2 + Math.floor(sr() * 11), L = 3 + Math.floor(sr() * 4);
        mg.fillStyle = "#2a241f"; mg.beginPath(); mg.moveTo(sx - 2, y + 4); mg.lineTo(sx + 2, y + 4); mg.lineTo(sx, y + 4 + L); mg.closePath(); mg.fill();
        mg.fillStyle = "#6a5a4a"; mg.fillRect(sx - 1, y + 4, 1, Math.max(1, L - 2));
      }
    }
    if (wallAt(tx2 - 1, ty)) { mg.fillStyle = "rgba(0,0,0,0.28)"; mg.fillRect(x, y, 3, TS); }
    if (wallAt(tx2 + 1, ty)) { mg.fillStyle = "rgba(0,0,0,0.2)"; mg.fillRect(x + TS - 2, y, 2, TS); }
  }
  function caveFloor(mg: CanvasRenderingContext2D, t: number, x: number, y: number, tx2: number, ty: number): void {
    mg.fillStyle = ["#4a4036", "#50453b", "#443a31"][Math.floor(sr() * 3)]; mg.fillRect(x, y, TS, TS);
    for (let i = 0; i < 6; i++) { mg.fillStyle = sr() < 0.5 ? "#4a3f35" : "#2b251f"; mg.fillRect(x + Math.floor(sr() * 14), y + Math.floor(sr() * 14), 1 + Math.floor(sr() * 2), 1); }
    if (t === 1) {
      mg.fillStyle = "rgba(150,125,95,0.22)"; mg.fillRect(x, y + 2, TS, 12);
      if (sr() < 0.5) { mg.fillStyle = "#6a5a4a"; mg.fillRect(x + Math.floor(sr() * 12), y + 3 + Math.floor(sr() * 9), 3, 1); }
      if (sr() < 0.25) { mg.fillStyle = "#6a8c98"; mg.fillRect(x + Math.floor(sr() * 13), y + 3 + Math.floor(sr() * 9), 1, 1); }
    }
    floorAO(mg, x, y, tx2, ty, true);
  }
  function caveT(mg: CanvasRenderingContext2D, ng: CanvasRenderingContext2D, t: number, x: number, y: number, tx2: number, ty: number, init: boolean): boolean {
    let mc = "#3b332c";
    if (t === 4) { rockWall(mg, x, y, tx2, ty, CAVEP); mc = "#241e1a"; }
    else if (t === 1) mc = "#6a5a48";
    else if (t === 0) mc = "#3b332c";
    else if (t === 5) {
      mg.fillStyle = "#1f3a48"; mg.beginPath(); mg.ellipse(x + 8, y + 9, 6.5, 4, 0, 0, 6.283); mg.fill();
      mg.fillStyle = "#2f5a6e"; mg.beginPath(); mg.ellipse(x + 7, y + 8, 4.5, 2.5, 0, 0, 6.283); mg.fill();
      mg.fillStyle = "#a8e0f0"; mg.fillRect(x + 5, y + 7, 2, 1); mc = "#2a5a70";
    } else if (t === 7) {
      const k = Math.floor(sr() * 3), cap = ["#5af0d8", "#2ac8b0", "#b8f060"][k], hi = ["#c8fff4", "#8af0e0", "#eaffb0"][k];
      for (let n = 0; n < 3; n++) {
        const px = x + 3 + Math.floor(sr() * 9), py = y + 6 + Math.floor(sr() * 7);
        mg.fillStyle = "rgba(90,240,210,0.14)"; mg.beginPath(); mg.ellipse(px, py, 6, 4, 0, 0, 6.283); mg.fill();
        mg.fillStyle = "#cdd8c4"; mg.fillRect(px, py, 1, 3); mg.fillStyle = cap; mg.fillRect(px - 2, py - 1, 5, 2); mg.fillStyle = hi; mg.fillRect(px - 1, py - 2, 3, 1);
      }
      if (init) cfun.push({ x: x + 8, y: y + 8, k }); mc = "#3ac8b0";
    } else if (t === 16) {
      for (let n = 0; n < 2; n++) { const px = x + 4 + n * 7, h = 5 + Math.floor(sr() * 4); mg.fillStyle = "#2c2621"; mg.beginPath(); mg.moveTo(px - 3, y + 14); mg.lineTo(px + 3, y + 14); mg.lineTo(px, y + 14 - h); mg.closePath(); mg.fill(); mg.fillStyle = "#6a5a4a"; mg.fillRect(px - 1, y + 14 - h + 2, 1, h - 3); }
    } else return false;
    ng.fillStyle = mc; ng.fillRect(tx2, ty, 1, 1); return true;
  }
  function cascFloor(mg: CanvasRenderingContext2D, x: number, y: number, tx2: number, ty: number): void {
    mg.fillStyle = ["#4b5b62", "#51626a", "#46555c"][Math.floor(sr() * 3)]; mg.fillRect(x, y, TS, TS);
    for (let i = 0; i < 6; i++) { const r = sr(); mg.fillStyle = r < 0.35 ? "#3f6a4a" : r < 0.65 ? "#6f8e9a" : "#38474e"; mg.fillRect(x + Math.floor(sr() * 14), y + Math.floor(sr() * 14), 1 + Math.floor(sr() * 2), 1); }
    floorAO(mg, x, y, tx2, ty, false);
  }
  function cascT(mg: CanvasRenderingContext2D, ng: CanvasRenderingContext2D, t: number, x: number, y: number, tx2: number, ty: number): boolean {
    const z = cascZone(ty); let mc = "";
    if (t === 4 && z) { rockWall(mg, x, y, tx2, ty, CASCP); mc = "#27323a"; }
    else if (t === 1 && z) {
      mg.fillStyle = "#69808a"; mg.fillRect(x, y, TS, TS); mg.fillStyle = "#5a7079"; mg.fillRect(x, y + 7 + ((tx2 + ty) % 2), TS, 1);
      mg.fillRect(x + (ty % 2 ? 5 : 10), y, 1, 7); mg.fillRect(x + (ty % 2 ? 10 : 4), y + 8, 1, 8);
      for (let i = 0; i < 4; i++) { mg.fillStyle = sr() < 0.5 ? "#86a0aa" : "#4f7a58"; mg.fillRect(x + Math.floor(sr() * 14), y + Math.floor(sr() * 14), 2, 1); }
      mg.fillStyle = "rgba(190,220,235,0.1)"; mg.fillRect(x, y, TS, 5); floorAO(mg, x, y, tx2, ty, false); mc = "#7a929c";
    } else if (t === 11) {
      mg.fillStyle = "#2a5866"; mg.fillRect(x, y, TS, TS); mg.fillStyle = "#367080"; for (let i = 0; i < 3; i++) mg.fillRect(x + Math.floor(sr() * 13), y + Math.floor(sr() * 12), 2, 4);
      mg.fillStyle = "rgba(0,0,0,0.3)"; mg.fillRect(x + 2, y + 3, 13, 13); mg.fillStyle = "#6d7f86"; mg.fillRect(x + 1, y + 1, 14, 14);
      mg.fillStyle = "#8aa0a8"; mg.fillRect(x + 2, y + 2, 12, 2); mg.fillRect(x + 2, y + 2, 2, 12); mg.fillStyle = "#56676e"; mg.fillRect(x + 6, y + 8, 5, 1); mg.fillRect(x + 8, y + 6, 1, 4); mc = "#8a9aa2";
    } else if (t === 17) {
      mg.fillStyle = "#2a5470"; mg.fillRect(x, y, TS, TS); for (let k = 0; k < 4; k++) { mg.fillStyle = k % 2 ? "#3a7090" : "#1f4560"; mg.fillRect(x + k * 4, y, 2, TS); } mc = "#6aa8c8";
    } else if (t === 18) {
      mg.fillStyle = "#202a32"; mg.fillRect(x, y, TS, TS);
      for (let i = 0; i < 6; i++) { mg.fillStyle = sr() < 0.5 ? "#33444f" : "#161e24"; mg.fillRect(x + Math.floor(sr() * 14), y + Math.floor(sr() * 14), 2, 1); }
      mg.fillStyle = "rgba(150,200,225,0.16)"; mg.fillRect(x, y + 4 + ((tx2 * 3) % 5), TS, 1); mc = "#3a5060";
    } else if (t === 0 && z) mc = "#4b5b62";
    else if (t === 16 && z) {
      mg.fillStyle = "#5a6a70"; mg.beginPath(); mg.ellipse(x + 8, y + 10, 6, 4.5, 0, 0, 6.283); mg.fill(); mg.fillStyle = "#7a8e96"; mg.fillRect(x + 5, y + 7, 4, 2); mg.fillStyle = "#3f6a4a"; mg.fillRect(x + 9, y + 9, 3, 2); mc = "#4b5b62";
    } else return false;
    ng.fillStyle = mc; ng.fillRect(tx2, ty, 1, 1); return true;
  }
  function paintMap(): void {
    mapC = mk(MW * TS, MH * TS); miniC = mk(MW, MH);
    cans = []; cfun = []; seed = lc.seed * 7 + 1;
    for (let ty = 0; ty < MH; ty++) for (let tx2 = 0; tx2 < MW; tx2++) paintT(tx2, ty, true);
  }
  function paintT(tx2: number, ty: number, init: boolean): void {
    const mg = g2(mapC), ng = g2(miniC);
    {
      const t = M[ty * MW + tx2], x = tx2 * TS, y = ty * TS;
      if (lc.mech === "cueva") caveFloor(mg, t, x, y, tx2, ty);
      else if (lc.mech === "cascada" && cascZone(ty)) cascFloor(mg, x, y, tx2, ty);
      else {
        mg.fillStyle = GRASS[reg][Math.floor(sr() * 3)]; mg.fillRect(x, y, TS, TS);
        for (let i = 0; i < 5; i++) { mg.fillStyle = sr() < 0.5 ? (reg ? "#2c5446" : "#2e6a34") : (reg ? "#16322a" : "#1a3e20"); mg.fillRect(x + Math.floor(sr() * 15), y + Math.floor(sr() * 15), 1, 2); }
      }
      if (lc.mech === "cueva" ? caveT(mg, ng, t, x, y, tx2, ty, init) : lc.mech === "cascada" && cascT(mg, ng, t, x, y, tx2, ty)) return;
      if (t === 1) { mg.fillStyle = reg ? "#5a4a3a" : "#6a4a2a"; mg.fillRect(x, y, TS, TS); for (let i = 0; i < 4; i++) { mg.fillStyle = sr() < 0.5 ? "#7a5a36" : "#4e3820"; mg.fillRect(x + Math.floor(sr() * 14), y + Math.floor(sr() * 14), 2, 1); } }
      else if (t === 2) { mg.fillStyle = reg ? "#24343a" : "#3b2b17"; mg.fillRect(x, y, TS, TS); mg.fillStyle = reg ? "#33474e" : "#54401f"; for (let i = 0; i < 3; i++) mg.fillRect(x + Math.floor(sr() * 10), y + Math.floor(sr() * 15), 5, 1); }
      else if (t === 3 || t === 16) { mg.fillStyle = "rgba(0,0,0,0.3)"; mg.beginPath(); mg.ellipse(x + 8, y + 11, 8, 4, 0, 0, 6.283); mg.fill(); mg.fillStyle = "#3e2614"; mg.fillRect(x + 5, y + 3, 6, 10); mg.fillRect(x + 3, y + 11, 10, 2); mg.fillStyle = "#5a3a1e"; mg.fillRect(x + 6, y + 4, 2, 8); if (init) cans.push({ x: x + 8, y: y + 2, v: Math.floor(sr() * 3), palm: false, id: ty * MW + tx2 }); }
      else if (t === 4) { mg.fillStyle = "rgba(0,0,0,0.3)"; mg.fillRect(x + 2, y + 11, 13, 4); mg.fillStyle = "#4a4844"; mg.fillRect(x + 2, y + 4, 12, 10); mg.fillRect(x + 4, y + 2, 8, 2); mg.fillStyle = "#6e6c66"; mg.fillRect(x + 4, y + 4, 6, 3); mg.fillStyle = reg ? "#3a6a50" : "#3a6a34"; mg.fillRect(x + 3, y + 3, 3, 2); }
      else if (t === 5) { mg.fillStyle = reg ? "#2a5a48" : "#2f6a34"; mg.fillRect(x + 3, y + 6, 10, 7); mg.fillRect(x + 5, y + 4, 6, 2); mg.fillStyle = reg ? "#3a7060" : "#3c7e40"; mg.fillRect(x + 5, y + 6, 3, 2); }
      else if (t === 6) { mg.fillStyle = "#6a5030"; mg.fillRect(x + 7, y + 2, 3, 12); mg.fillStyle = "#4a3418"; for (let k = 3; k < 14; k += 3) mg.fillRect(x + 7, y + k, 3, 1); if (init) cans.push({ x: x + 8, y: y + 2, v: 0, palm: true, id: ty * MW + tx2 }); }
      else if (t === 7) { const fc = ["#e8262b", "#ffd21a", "#ff7ab0", "#f0f0f0"]; for (let i = 0; i < 4; i++) { mg.fillStyle = fc[Math.floor(sr() * 4)]; mg.fillRect(x + 2 + Math.floor(sr() * 11), y + 2 + Math.floor(sr() * 11), 2, 2); } }
      else if (t === 8) { mg.fillStyle = reg ? "#24485a" : "#2a5866"; mg.fillRect(x, y, TS, TS); mg.fillStyle = reg ? "#30586a" : "#367080"; for (let i = 0; i < 3; i++) mg.fillRect(x + Math.floor(sr() * 13), y + Math.floor(sr() * 12), 2, 4); }
      else if (t === 9) { mg.fillStyle = "#08120c"; mg.fillRect(x, y, TS, TS); for (let i = 0; i < 3; i++) { mg.fillStyle = sr() < 0.5 ? "#102418" : "#0c1a12"; mg.beginPath(); mg.ellipse(x + sr() * 16, y + sr() * 16, 3 + sr() * 4, 2 + sr() * 3, 0, 0, 6.283); mg.fill(); } if (sr() < 0.2) { mg.fillStyle = "#1e3a22"; mg.fillRect(x + Math.floor(sr() * 14), y + Math.floor(sr() * 14), 1, 1); } }
      else if (t === 10) { mg.fillStyle = "#4a3a22"; mg.fillRect(x, y, TS, TS); for (let i = 0; i < 4; i++) { mg.fillStyle = sr() < 0.5 ? "#3a2c18" : "#56462a"; mg.fillRect(x + Math.floor(sr() * 12), y + Math.floor(sr() * 14), 3 + Math.floor(sr() * 3), 1); } if (sr() < 0.15) { mg.fillStyle = "#6a5a3a"; mg.fillRect(x + Math.floor(sr() * 13), y + Math.floor(sr() * 13), 2, 2); } }
      else if (t === 11) { mg.fillStyle = "#3a3630"; mg.fillRect(x, y, TS, TS); mg.fillStyle = "#5e5a52"; mg.fillRect(x + 1, y + 1, 14, 14); mg.fillStyle = "#6e6a60"; mg.fillRect(x + 2, y + 2, 12, 2); mg.fillStyle = "#4a4640"; mg.fillRect(x + 6, y + 7, 4, 1); mg.fillRect(x + 7, y + 6, 1, 3); }
      else if (t === 12) { mg.fillStyle = "#5e3c20"; mg.fillRect(x, y, TS, TS); for (let i = 0; i < 4; i++) { mg.fillStyle = sr() < 0.5 ? "#4a2e16" : "#7a5030"; mg.fillRect(x + Math.floor(sr() * 6), y + Math.floor(sr() * 15), 6 + Math.floor(sr() * 8), 1); } }
      else if (t === 13) { mg.fillStyle = lc.mech === "ceibo" ? "#2a5a26" : reg ? "#2e5a40" : "#3a6a2e"; mg.fillRect(x, y, TS, TS); for (let i = 0; i < 5; i++) { mg.fillStyle = sr() < 0.5 ? "#4a8a3a" : "#1e4a1e"; mg.fillRect(x + Math.floor(sr() * 14), y + Math.floor(sr() * 14), 2, 2); } }
      if ((t === 12 || t === 13) && ty + 1 < MH && M[(ty + 1) * MW + tx2] === 9) { mg.fillStyle = "#2a1808"; mg.fillRect(x, y + 13, TS, 3); }
      else if (t === 14) { mg.fillStyle = "#3a2a18"; mg.fillRect(x, y, TS, TS); for (let k = 0; k < 4; k++) { mg.fillStyle = "#5a3a1e"; mg.fillRect(x + 1 + k * 4, y + 2, 2, 13); mg.fillStyle = "#8a2a3a"; mg.fillRect(x + k * 4, y + 4 + (k % 2) * 4, 4, 1); mg.fillRect(x + 2 + k * 4, y + 9 - (k % 2) * 3, 3, 1); } mg.fillStyle = "#e05a6a"; mg.fillRect(x + 3, y + 3, 1, 1); mg.fillRect(x + 11, y + 6, 1, 1); }
      else if (t === 15) { mg.fillStyle = "rgba(0,0,0,0.3)"; mg.fillRect(x + 2, y + 12, 13, 4); mg.fillStyle = "#4a4844"; mg.fillRect(x + 3, y + 2, 10, 12); mg.fillStyle = "#6e6c66"; mg.fillRect(x + 4, y + 3, 8, 3); mg.fillStyle = "#2a2826"; mg.fillRect(x + 5, y + 6, 6, 4); }
      else if (t === 17) { mg.fillStyle = "#2a5470"; mg.fillRect(x, y, TS, TS); for (let k = 0; k < 4; k++) { mg.fillStyle = k % 2 ? "#3a7090" : "#1f4560"; mg.fillRect(x + k * 4, y, 2, TS); } mg.fillStyle = "#cfe8f4"; mg.fillRect(x + Math.floor(sr() * 13), y + 12, 3, 2); }
      else if (t === 19) { mg.fillStyle = "#3a2614"; mg.fillRect(x, y, TS, TS); mg.fillStyle = "#6a4a2c"; mg.fillRect(x + 1, y + 1, 14, 13); mg.fillStyle = "#8a6a40"; mg.fillRect(x + 2, y + 1, 11, 3); for (let i = 0; i < 4; i++) { mg.fillStyle = sr() < 0.5 ? "#4a3220" : "#9a8a70"; mg.fillRect(x + 2 + Math.floor(sr() * 11), y + 5 + Math.floor(sr() * 8), 2 + Math.floor(sr() * 2), 2); } mg.fillStyle = "rgba(0,0,0,0.35)"; mg.fillRect(x, y + 14, TS, 2); }
      else if (t === 20) { mg.fillStyle = reg ? "#2e2a26" : "#33281c"; mg.fillRect(x, y, TS, TS); for (let k = 0; k < 5; k++) { const sx = x + 1 + Math.floor(sr() * 13), sy = y + 5 + Math.floor(sr() * 9); mg.fillStyle = "#1a120c"; mg.beginPath(); mg.moveTo(sx - 2, sy + 2); mg.lineTo(sx + 2, sy + 2); mg.lineTo(sx, sy - 4); mg.closePath(); mg.fill(); mg.fillStyle = "#e0d0a8"; mg.fillRect(sx, sy - 3, 1, 3); mg.fillStyle = "#c04a4a"; mg.fillRect(sx, sy - 4, 1, 1); } }
      else if (t === 21) { const vt = (ty > 0 && M[(ty - 1) * MW + tx2] === 21) || (ty + 1 < MH && M[(ty + 1) * MW + tx2] === 21); mg.fillStyle = "rgba(0,0,0,0.3)"; if (vt) { mg.fillRect(x + 10, y, 4, TS); mg.fillStyle = "#5a3a1e"; mg.fillRect(x + 4, y, 7, TS); mg.fillStyle = "#7a5230"; mg.fillRect(x + 4, y, 2, TS); mg.fillStyle = "#3e2614"; mg.fillRect(x + 7, y + 3, 1, 5); } else { mg.fillRect(x, y + 11, TS, 4); mg.fillStyle = "#5a3a1e"; mg.fillRect(x, y + 5, TS, 7); mg.fillStyle = "#7a5230"; mg.fillRect(x, y + 5, TS, 2); mg.fillStyle = "#3e2614"; mg.fillRect(x + 3, y + 8, 5, 1); mg.fillRect(x + 10, y + 10, 4, 1); } mg.fillStyle = "#c8a070"; mg.fillRect(x + 7, y + 6, 1, 1); }
      ng.fillStyle = t === 19 ? "#8a6a40" : t === 20 ? "#b06a7a" : t === 21 ? "#9a6a3a" : t === 17 ? "#6aa8c8" : t === 14 ? "#c04a2a" : t === 15 ? "#ffb21a" : t === 16 ? "#0e2a14" : t === 8 ? "#3a8aaa" : t === 9 ? "#040806" : t === 10 ? "#5a4a28" : t === 11 ? "#8a8478" : t === 12 ? "#9a6a3a" : t === 13 ? "#5a9a4a" : t === 1 ? "#8a6a3a" : t === 2 ? "#3a5a6a" : t === 3 ? "#0e2a14" : t === 4 ? "#6a6a6a" : t === 6 ? "#a04020" : reg ? "#2a4a40" : "#2a5a30"; ng.fillRect(tx2, ty, 1, 1);
    }
  }
  const canSpr: HTMLCanvasElement[][] = [[], []];
  for (let rg = 0; rg < 2; rg++) for (let v = 0; v < 3; v++) {
    const c = mk(36, 30), cg = g2(c); seed = 900 + rg * 10 + v;
    const cols = rg ? ["#0f2e28", "#164036", "#1e5040", "#2e6a58"] : ["#113a1c", "#1a4a24", "#24602c", "#3a7e3a"];
    cg.fillStyle = cols[0]; cg.beginPath(); cg.ellipse(18, 15, 17, 13, 0, 0, 6.283); cg.fill();
    for (let i = 0; i < 9; i++) { cg.fillStyle = cols[1 + (i % 2)]; cg.beginPath(); cg.ellipse(sra(8, 28), sra(6, 22), sra(5, 9), sra(4, 7), 0, 0, 6.283); cg.fill(); }
    cg.fillStyle = cols[3]; for (let i = 0; i < 18; i++) cg.fillRect(Math.floor(sra(6, 28)), Math.floor(sra(3, 16)), 2, 1);
    canSpr[rg].push(c);
  }
  function drawPalm(x: number, y: number, fruit: boolean): void {
    g.fillStyle = reg ? "#2a6a50" : "#2f7a34";
    for (let i = 0; i < 7; i++) { const a = -Math.PI + (i * Math.PI) / 6; g.save(); g.translate(x, y); g.rotate(a); g.fillRect(0, -1, 13, 2); g.restore(); }
    g.fillStyle = reg ? "#3a8a68" : "#4a9a44"; g.fillRect(x - 2, y - 2, 4, 3);
    if (fruit) { rect(x - 3, y + 1, 2, 2, "#d8401c"); rect(x, y + 2, 2, 2, "#e85a1c"); rect(x + 2, y + 1, 2, 2, "#c8301c"); }
  }

  function mkEnt(k: EK, x: number, y: number): Ent {
    const hpB: Record<EK, number> = { sombra: 26, murci: 16, espinero: 34, guardian: 90, jaguar: 520, lazo: 14 };
    const spB: Record<EK, number> = { sombra: 30, murci: 42, espinero: 0, guardian: 22, jaguar: 50, lazo: 34 };
    const rB: Record<EK, number> = { sombra: 6, murci: 5, espinero: 6, guardian: 8, jaguar: 13, lazo: 5 };
    const elite = (stageI === 8 || stageI === 9) && Math.random() < (stageI === 9 ? 0.3 : 0.2) && k !== "jaguar" && k !== "lazo";
    const m = (reg ? 1.45 : 1) * (elite ? 1.6 : 1) * (stageI === 1 ? 0.45 : 1) * (stageI === 8 || stageI === 9 ? 1.2 : 1);
    const hp = k === "jaguar" ? hpB.jaguar : hpB[k] * m;
    return { k, x, y, kx: 0, ky: 0, hp, max: hp, r: rB[k], spd: spB[k] * (reg ? 1.15 : 1) * (stageI === 1 ? 0.5 : 1), st: "", t: rnd(0, 1), cd: rnd(0.5, 2), hc: 0, fl: 0, pois: 0, bleed: 0, burn: 0, dot: 0, stun: 0, mark: 0, ax: 1, ay: 0, dead: false, elite, oc: 0, ph: 0 };
  }
  function freeSpot(minD: number, maxD: number): number[] | null {
    for (let i = 0; i < 40; i++) { const a = rnd(0, 6.283), d = rnd(minD, maxD), x = P.x + Math.cos(a) * d, y = P.y + Math.sin(a) * d; if (x > 40 && y > 40 && x < MW * TS - 40 && y < MH * TS - 40 && !boxHit(x, y, 6) && tileAt(x, y) !== 2 && tileAt(x, y) !== 11 && !fallTile(x, y)) return [x, y]; }
    return null;
  }

  // ---------- niveles nuevos: generación y reglas ----------
  const NLT: Record<string, number> = { "#": 3, T: 3, r: 4, ".": 0, "-": 1, "~": 8, "=": 12, b: 5, ",": 7, p: 6, o: 13, "^": 20, L: 21, X: 19, w: 14, m: 10, W: 17 };
  interface AmbS { d: NLA; i: number; st: number; wave: number; cnt: number[]; ents: Ent[]; pend: { x: number; y: number; t: number; k: EK }[]; tiles: number[]; orig: number[]; chunks: number[]; corig: number[]; falls: { x: number; y: number; t: number }[]; slT: number; nxT: number }
  let ambs: AmbS[] = [], nlN = 0, nlPlan: string[] = [], nlMk: { x: number; y: number; c: string }[] = [], nlBoss = [0, 0];
  let cageG: { x: number; y: number; open: boolean; t: number; req?: boolean } | null = null;
  const entZ = new WeakMap<Ent, number>();
  const zoneOf = (tx2: number, ty: number): number => { const dx = tx2 - (MW - 1) / 2, dy = ty - (MH - 1) / 2; return Math.abs(dx) > Math.abs(dy) ? (dx < 0 ? 0 : 2) : dy > 0 ? 1 : 3; };
  function genNew(st: Stage): { start: number[]; fp: number[][]; exit: number[]; npc: number[] } {
    const rows = NL[st.id].map; MH = rows.length; MW = rows[0].length; M = new Uint8Array(MW * MH); seed = lc.seed;
    let start = [3, 3], exit = [MW - 3, 3]; const fp: number[][] = []; nlMk = [];
    for (let y = 0; y < MH; y++) for (let x = 0; x < MW; x++) {
      const ch = rows[y][x]; let t = NLT[ch];
      if (t === undefined) { t = 0; if (ch === "S") start = [x, y]; else if (ch === "E") exit = [x, y]; else if (ch >= "1" && ch <= "9") fp[Number(ch) - 1] = [x, y]; else nlMk.push({ x, y, c: ch }); }
      else if (t === 3 && reg && ch === "#" && sr() < 0.3) t = 4;
      M[y * MW + x] = t;
    }
    scG = []; scLever = []; sw = null; secG = [];
    return { start, fp: fp.filter((q: number[]) => !!q), exit, npc: [0, 0] };
  }
  function nlFree(r: number[], z: number, minP: number): number[] | null {
    for (let i = 0; i < 120; i++) {
      const tx2 = Math.floor(rnd(r[0], r[2] + 1)), ty = Math.floor(rnd(r[1], r[3] + 1)); if (tx2 < 2 || ty < 2 || tx2 >= MW - 2 || ty >= MH - 2) continue;
      const t = M[ty * MW + tx2], x = tx2 * TS + 8, y = ty * TS + 8;
      if (solidT(t) || t === 8 || t === 9 || t === 20 || t === 21 || t === 12 || boxHit(x, y, 6)) continue;
      if (z >= 0 && zoneOf(tx2, ty) !== z) continue;
      if (Math.hypot(x - P.x, y - P.y) < minP) continue;
      return [x, y];
    }
    return null;
  }
  function nlSplit(N: number, ws: number[]): number[] {
    const tot = ws.reduce((a: number, b: number) => a + b, 0) || 1, raw = ws.map((w: number) => (N * w) / tot), out = raw.map((v: number) => Math.floor(v));
    let left = N - out.reduce((a: number, b: number) => a + b, 0); const ord = raw.map((v: number, i: number) => [v - Math.floor(v), i]).sort((a: number[], b: number[]) => b[0] - a[0]);
    for (let k = 0; left > 0 && ord.length; k = (k + 1) % ord.length) { out[ord[k][1]]++; left--; }
    return out;
  }
  function initNew(st: Stage): void {
    const D = NL[st.id], mini = st.id === "mini"; nlN = Math.max(0, Math.floor(cantidad_enemigos[D.key])); ambs = []; cageG = null;
    const plan: { o: number; t: string }[] = [];
    D.a.forEach((d: NLA, i: number) => ambs.push({ d, i, st: 0, wave: 0, cnt: d.waves.map(() => 0), ents: [], pend: [], tiles: [], orig: [], chunks: [], corig: [], falls: [], slT: 1.2, nxT: 0 }));
    const items: { w: number; g?: NLG; a?: number; v?: number }[] = [];
    if (!mini) { D.g.forEach((g: NLG) => items.push({ w: g.w, g })); D.a.forEach((a: NLA, ai: number) => a.waves.forEach((w: number, vi: number) => items.push({ w, a: ai, v: vi }))); }
    const cnt = nlSplit(mini ? 0 : nlN, items.map((it: { w: number }) => it.w));
    items.forEach((it: { w: number; g?: NLG; a?: number; v?: number }, k: number) => {
      const n = cnt[k];
      if (it.g) { const g = it.g; for (let j = 0; j < n; j++) { const sp = nlFree(g.r, -1, 90); if (sp) ents.push(mkEnt(g.mix[j % g.mix.length], sp[0], sp[1])); } plan.push({ o: g.o, t: `${g.n}: ${n} (ya esperan en x${g.r[0]}-${g.r[2]}, y${g.r[1]}-${g.r[3]})` }); }
      else { const A = ambs[it.a as number], v = it.v as number; A.cnt[v] = n; plan.push({ o: A.d.o + v * 0.1, t: `${A.d.n}${A.d.waves.length > 1 ? ", oleada " + (v + 1) : ""}: ${n} (${A.d.pre ? "ya esperan dentro de la subregión" : A.d.slide ? "salen al entrar y cae tierra" : "salen al entrar y las espinas cierran la sala"})` }); }
    });
    for (const A of ambs) if (A.d.pre) { for (let j = 0; j < A.cnt[0]; j++) { const sp = nlFree(A.d.r, A.d.zone === undefined ? -1 : A.d.zone, 90); if (sp) { const e = mkEnt(A.d.mix[j % A.d.mix.length], sp[0], sp[1]); ents.push(e); A.ents.push(e); entZ.set(e, A.d.zone === undefined ? -1 : A.d.zone); } } A.wave = 1; }
    for (const m of nlMk) { const x = m.x * TS + 8, y = m.y * TS + 8; if (m.c === "C") npcs.push({ x, y, k: "cofre", done: false }); else if (m.c === "G") npcs.push({ x, y, k: "garza", done: false }); else if (m.c === "A") npcs.push({ x, y, k: "altar", done: false }); else if (m.c === "J") cageG = { x, y, open: false, t: 0 }; else if (m.c === "K") nlBoss = [x, y]; }
    if (mini) {
      const b = mkEnt("jaguar", nlBoss[0], nlBoss[1]); b.hp = b.max = 1500; ents.push(b);
      const esc = Math.max(0, nlN - 1); for (let j = 0; j < esc; j++) { const sp = nlFree([4, 8, 23, 15], -1, 70); if (sp) ents.push(mkEnt("sombra", sp[0], sp[1])); }
      plan.push({ o: 1, t: "Emboscado de corteza (mini jefe): 1, arriba al centro de la arena" }); if (esc) plan.push({ o: 2, t: `escoltas: ${esc}` });
      if (ambs[0]) closeAmb(ambs[0], true);
    }
    if (st.id === "b2") chestSeen = true;
    nlPlan = plan.sort((a: { o: number }, b: { o: number }) => a.o - b.o).map((q: { t: string }) => q.t);
    if (DEBUG) {
      console.log(`Ok, este nivel tiene ${nlN} ${nlN === 1 ? "enemigo" : "enemigos"}, los ubico de acuerdo a esto`);
      console.log(`[${st.n}] cantidad_enemigos.${D.key} = ${nlN}\n- ` + nlPlan.join("\n- "));
    }
  }
  function closeAmb(A: AmbS, quiet?: boolean): void {
    A.st = 1; A.tiles = []; A.orig = [];
    for (const r of A.d.gates) for (let y = r[1]; y <= r[3]; y++) for (let x = r[0]; x <= r[2]; x++) { const i = y * MW + x; A.tiles.push(i); A.orig.push(M[i]); M[i] = A.d.slide ? 19 : 14; }
    repaint(A.tiles); cans = cans.filter((c: Can) => A.tiles.indexOf(c.id) < 0);
    if (!quiet) { shake = 6; noise(0.5, 300, 1, 0.06); tone(110, 0.6, "sawtooth", 0.05, 60); }
  }
  function spawnWave(A: AmbS): void {
    const n = A.cnt[A.wave] || 0;
    for (let k = 0; k < n; k++) { const sp = nlFree(A.d.r, -1, 56); if (!sp) continue; const t = 0.8 + k * 0.22; A.pend.push({ x: sp[0], y: sp[1], t, k: A.d.mix[k % A.d.mix.length] }); tels.push({ x: sp[0], y: sp[1], r: 16, t: 0, max: t, a: 0, len: 0 }); }
    A.wave++;
  }
  function openAmb(A: AmbS): void {
    A.st = 2; A.tiles.forEach((i: number, k: number) => { M[i] = A.orig[k]; }); repaint(A.tiles);
    A.chunks.forEach((i: number, k: number) => { M[i] = A.corig[k]; burst((i % MW) * TS + 8, Math.floor(i / MW) * TS + 8, 6, "#8a6a40", 60); }); repaint(A.chunks); A.chunks = []; A.falls = [];
    if (A.d.open) for (const o of A.d.open) {
      const ids: number[] = [];
      for (let y = Math.floor(o[1] - o[2]); y <= Math.ceil(o[1] + o[2]); y++) for (let x = Math.floor(o[0] - o[2]); x <= Math.ceil(o[0] + o[2]); x++) { const i = y * MW + x; if (x > 1 && y > 1 && x < MW - 2 && y < MH - 2 && M[i] === 19 && Math.hypot(x - o[0], y - o[1]) <= o[2]) { M[i] = 1; ids.push(i); burst(x * TS + 8, y * TS + 8, 5, "#8a6a40", 70); } }
      repaint(ids); tels.push({ x: o[0] * TS + 8, y: o[1] * TS + 8, r: 40, t: 0, max: -0.6, a: 0, len: 0 });
    }
    if (A.d.boss) return;
    gainExp(20); picks.push({ x: P.x + 12, y: P.y, t: 0 }); tone(523, 0.2, "triangle", 0.05, 0); tone(784, 0.3, "triangle", 0.05, 0, 0.12);
    const last = ambs.every((q: AmbS) => q.st === 2);
    say(A.d.pre ? (last ? "¡Despejaste las 4 subregiones! Ve a la salida" : "¡Subregión despejada! La tierra se abrió hacia la siguiente") : A.d.slide ? "¡Oleada vencida! La tierra del derrumbe se deshace" : "¡Emboscada superada! Las espinas se retiran", 2.8);
  }
  function pushOut(o: { x: number; y: number }): void {
    if (!boxHit(o.x, o.y, 4)) return;
    for (let rr = 1; rr <= 5; rr++) for (let k = 0; k < 8; k++) { const a = (k * 6.283) / 8, x = o.x + Math.cos(a) * rr * 10, y = o.y + Math.sin(a) * rr * 10; if (!boxHit(x, y, 5) && !fallTile(x, y)) { o.x = x; o.y = y; return; } }
  }
  function updSlide(A: AmbS, dt: number): void {
    A.slT -= dt;
    if (A.slT <= 0 && A.chunks.length < 24) {
      A.slT = 1.9; const r = A.d.r;
      for (let i = 0; i < 40; i++) {
        const x = Math.floor(rnd(r[0] + 1, r[2])), y = Math.floor(rnd(r[1] + 1, r[3])); let ok = true;
        for (let dy = -1; dy <= 2 && ok; dy++) for (let dx = -1; dx <= 2; dx++) { const t = M[(y + dy) * MW + x + dx]; if (solidT(t) || t === 8) { ok = false; break; } }
        if (!ok || A.falls.some((f: { x: number; y: number }) => Math.abs(f.x - x) < 4 && Math.abs(f.y - y) < 4) || Math.hypot(x * TS + 16 - P.x, y * TS + 16 - P.y) < 44) continue;
        A.falls.push({ x, y, t: 0 }); noise(0.4, 250, 1, 0.04); break;
      }
    }
    for (const f of A.falls) {
      f.t += dt; if (f.t < 1.1) continue;
      const ids: number[] = []; for (let dy = 0; dy < 2; dy++) for (let dx = 0; dx < 2; dx++) { const i = (f.y + dy) * MW + f.x + dx; ids.push(i); A.chunks.push(i); A.corig.push(M[i]); M[i] = 19; }
      repaint(ids); shake = Math.max(shake, 5); thud(0.08); burst(f.x * TS + 16, f.y * TS + 16, 14, "#8a6a40", 90);
      if (P.x > f.x * TS - 4 && P.x < f.x * TS + 36 && P.y > f.y * TS - 4 && P.y < f.y * TS + 36) { hurtP(12, f.x * TS + 16, f.y * TS + 16); }
      pushOut(P); for (const e of ents) if (!e.dead) pushOut(e);
    }
    A.falls = A.falls.filter((f: { t: number }) => f.t < 1.1);
  }
  const nlReady = (): boolean => ambs.every((a: AmbS) => a.st === 2);
  // 0: no dispara; 1: dispara normal; 2: dispara por encima del muro de tierra (meganivel, si estás pegado al muro)
  function nlShoot(e: Ent): number {
    if (lc.mech !== "mega") return 1; const ez = entZ.get(e); if (ez === undefined || ez < 0) return 1;
    const tx2 = Math.floor(P.x / TS), ty = Math.floor(P.y / TS), pz = zoneOf(tx2, ty); if (ez === pz) return 1;
    if ((ez + 2) % 4 === pz) return 0;
    for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) if (M[(ty + dy) * MW + tx2 + dx] === 19) return 2;
    return 0;
  }
  function nlLabel(dn: number, rq: number): string[] {
    const A = ambs.find((a: AmbS) => a.st === 1 && !a.d.boss);
    if (A) { const n = A.ents.filter((e: Ent) => !e.dead).length + A.pend.length + A.cnt.slice(A.wave).reduce((a: number, b: number) => a + b, 0); return [A.d.pre ? `Subregión ${A.i + 1}/4 · quedan ${n}` : `Emboscada · quedan ${n}`, "#ff8a6a"]; }
    if (exitOpen) return ["¡A la salida!", "#ffd27a"];
    if (lc.mech === "mega") return [`Subregiones ${ambs.filter((a: AmbS) => a.st === 2).length}/${ambs.length}`, "#f4ead8"];
    if (dn >= rq && !nlReady()) return ["Falta una emboscada", "#ffb08a"];
    return [`Plumas ${dn}/${rq}`, "#f4ead8"];
  }
  function updNew(dt: number): void {
    if (!NL[STAGES[stageI].id] || scene !== "top") return;
    if (P.dash <= 0 && fallTile(P.x, P.y)) { fallT += dt; if (fallT > 0.12) fallP(); }
    else { fallT = 0; if (P.dash <= 0 && !fallTile(P.x - 5, P.y) && !fallTile(P.x + 5, P.y) && !fallTile(P.x, P.y - 5) && !fallTile(P.x, P.y + 5)) { lastSafe[0] = P.x; lastSafe[1] = P.y; } }
    if (tileAt(P.x, P.y) === 20 && P.dash <= 0 && P.inv <= 0 && hurtP(6, P.x, P.y + 4)) flo(P.x, P.y - 40, "¡Espinas!", "#ff8a6a");
    const ptx = Math.floor(P.x / TS), pty = Math.floor(P.y / TS);
    for (const A of ambs) {
      const r = A.d.r, inside = ptx >= r[0] && ptx <= r[2] && pty >= r[1] && pty <= r[3] && (A.d.zone === undefined || zoneOf(ptx, pty) === A.d.zone);
      if (A.st === 0 && inside && !A.d.boss) {
        if (A.d.pre) { A.st = 1; say(`${A.d.n}: ¡despéjala rápido! (${A.ents.filter((e: Ent) => !e.dead).length} enemigos)`, 2.4); }
        else { closeAmb(A); spawnWave(A); say(A.d.slide ? "¡Derrumbe! La tierra cierra el paso: vence a la oleada" : `¡Emboscada! Las espinas cerraron la sala: vence a los ${A.cnt.reduce((a: number, b: number) => a + b, 0)}`, 3); }
      }
      if (A.st !== 1) continue;
      for (const q of A.pend) { q.t -= dt; if (q.t <= 0) { const e = mkEnt(q.k, q.x, q.y); A.ents.push(e); ents.push(e); burst(q.x, q.y - 6, 12, "#2a1040", 60); } }
      A.pend = A.pend.filter((q: { t: number }) => q.t > 0);
      if (A.d.slide) updSlide(A, dt);
      const done = A.d.boss ? bossDead : !A.pend.length && A.ents.every((e: Ent) => e.dead);
      if (done) { if (!A.d.boss && A.wave < A.d.waves.length) { A.nxT += dt; if (A.nxT > 1.2) { A.nxT = 0; spawnWave(A); say("¡Segunda oleada! Vienen " + A.cnt[A.wave - 1] + " más", 2.4); } } else openAmb(A); }
    }
    if (cageG) {
      cageG.t += dt;
      if (!cageG.open && bossDead && cageG.req) {
        cageG.open = true; exitOpen = true; const c = cageG;
        const deco: BK[] = ["perico", "perico", "mirlo", "guacamayo", "vencejo", "perico", "carpintero"];
        deco.forEach((k: BK, i: number) => flys.push({ k, x: c.x + rnd(-8, 8), y: c.y - 10, vx: rnd(-60, 60), vy: -40 - i * 8, t: 2.4 }));
        for (const k of ["halcon", "eufonia"] as BK[]) flys.push({ k, x: c.x, y: c.y - 10, vx: rnd(-20, 20), vy: -30, t: 2.6 });
        chirp("halcon"); burst(c.x, c.y - 10, 20, "#ffd21a", 80);
        setTimeout(() => { if (scene === "top") say("¡La jaula se abrió! Solo el halcón y la eufonia te darán sus dones; las demás aves vuelven a la selva", 4.2); }, 1600);
      }
    }
    if (!exitOpen && STAGES[stageI].k === "lvl" && feas.filter((f: Fea) => !f.opt).every((f: Fea) => f.done) && nlReady()) { exitOpen = true; sayQ("¡El sendero de luz se abrió! Sigue la flecha hasta la salida", 3); }
  }
  function drawNewG(cx: number, cy: number): void {
    const D = NL[STAGES[stageI].id]; if (!D) return;
    if (D.hint && has("ermitano")) for (const h of D.hint) {
      const x = R0(h[0] * TS - cx), y = R0(h[1] * TS - cy); if (x < -30 || y < -30 || x > W + 30 || y > H + 30) continue;
      const a = 0.55 + 0.45 * Math.sin(sT * 5), c = `rgba(255,246,200,${a})`;
      if (h[2] === 0) { rect(x - 6, y, 12, 2, c); rect(x + 4, y - 2, 2, 6, c); rect(x + 6, y - 1, 1, 4, c); }
      else { rect(x, y - 6, 2, 12, c); rect(x - 2, y + 4, 6, 2, c); rect(x - 1, y + 6, 4, 1, c); }
      tx("DASH", x, y - 14, "#fff6c8", 8, 1);
    }
    if (cageG) {
      const x = R0(cageG.x - cx), y = R0(cageG.y - cy);
      if (x > -40 && y > -50 && x < W + 40 && y < H + 40) {
        g.fillStyle = "rgba(0,0,0,0.3)"; ell(x, y + 3, 17, 4);
        rect(x - 15, y, 30, 3, "#3a2614"); rect(x - 13, y - 25, 26, 3, "#6a4424"); rect(x - 15, y - 23, 30, 2, "#5a3a1e"); rect(x - 1, y - 29, 2, 4, "#5a3a1e");
        if (!cageG.open) { const sps: BK[] = ["perico", "halcon", "guacamayo", "eufonia", "mirlo", "perico"]; sps.forEach((sp: BK, i: number) => bird(x - 9 + (i % 3) * 9, y - 13 + Math.floor(i / 3) * 9 + (Math.sin(sT * 5 + i) > 0.6 ? -1 : 0), sp, sT * 3 + i, i % 2 === 0, 1)); }
        for (let k = 0; k < 7; k++) rect(x - 14 + Math.round(k * 4.6), y - 21, 1, 21, cageG.open && k === 6 ? "#5a3a1e" : "#a07a44");
        if (cageG.open) { rect(x + 15, y - 21, 1, 21, "#a07a44"); rect(x + 15, y - 21, 9, 1, "#a07a44"); rect(x + 15, y - 1, 9, 1, "#a07a44"); }
        else tx("Jaula", x, y - 38, "#ffd27a", 8, 1);
      }
    }
  }
  function drawNewT(cx: number, cy: number): void {
    for (const A of ambs) for (const f of A.falls) {
      const k = clamp(f.t / 1.1, 0, 1), x = f.x * TS - cx, y = f.y * TS - cy;
      g.fillStyle = `rgba(0,0,0,${0.2 + 0.35 * k})`; ell(x + 16, y + 18, 8 + 10 * k, 4 + 5 * k);
      g.strokeStyle = `rgba(255,120,60,${0.4 + 0.4 * Math.sin(sT * 20)})`; g.lineWidth = 1; g.strokeRect(x + 0.5, y + 0.5, 31, 31);
      const fy = y - (1 - k) * (1 - k) * 140; rect(x + 2, fy + 2, 28, 26, "#4a3220"); rect(x + 3, fy + 3, 26, 8, "#8a6a40"); rect(x + 8, fy + 14, 6, 4, "#9a8a70"); rect(x + 18, fy + 18, 5, 3, "#3a2614");
    }
  }
  function loadLevel(st: Stage): void {
    scene = "top"; sT = 0; lc = LCF[st.id]; reg = st.reg; racha = 0;
    const r = NL[st.id] ? genNew(st) : LV[st.id] ? genLevel(st) : genMap(st); paintMap();
    ents = []; projs = []; feas = []; parts = []; flos = []; tels = []; npcs = []; flys = []; picks = []; harvested = [];
    P.x = r.start[0] * TS + 8; P.y = r.start[1] * TS + 8; P.fx = 1; P.fy = 0; P.ammo = R.ammoMax; P.dash = 0; P.dashCd = 0; P.inv = 0; P.sta = 100; P.ab = [0, 0]; P.speedT = 0; P.orb = 0; P.cd = 0; P.blow = false; P.wpn = 0; P.sh3 = has("guacamayo") ? 3 : 0; P.shRg = 0; P.pal = 0; trail = []; chestSeen = false;
    exitX = r.exit[0] * TS + 8; exitY = r.exit[1] * TS + 8; exitOpen = false; doneT = -1; bossDead = false; spawnT = 2;
    const sps: Sp[] = st.sp || [];
    r.fp.forEach((p: number[], i: number) => feas.push({ x: p[0] * TS + 8, y: p[1] * TS + 8, sp: i < sps.length ? sps[i] : R.birds.length ? pick(R.birds) : "perico", done: false, prog: 0, opt: false }));
    if (lc.npc) npcs.push({ x: r.npc[0] * TS + 8, y: r.npc[1] * TS + 8, k: lc.npc, done: false });
    for (let i = 0; i < lc.n0; i++) { const s = freeSpot(140, 600); if (s) ents.push(mkEnt(pick(lc.mix), s[0], s[1])); }
    const nz = LZ[st.id] || 0;
    feas.forEach((f: Fea, fi: number) => { for (let k = 0; k < nz; k++) { const e = mkEnt("lazo", f.x + rnd(-20, 20), f.y + rnd(-14, 14)); e.ax = f.x + Math.cos(k * 2.4) * 22; e.ay = f.y + Math.sin(k * 2.4) * 16; e.ph = (k + fi) % 3; e.t = k * 1.3; ents.push(e); } });
    if (st.k === "lvl" && !LV[st.id] && !NL[st.id]) { const c = freeSpot(260, 700); if (c) npcs.push({ x: c[0], y: c[1], k: "cofre", done: false }); }
    const LL = LV[st.id]; logs = []; cages = []; isl = []; zones = []; ffs = []; rks = []; rkT = 3; rrT = 0; flowTg = -1; trapT = 0; fallT = 0; pIsl = false; islTip = false; zoneT = 0; zoneS = ""; ffT = 0.5;
    slabT = new Float32Array(MW * MH); slabS = new Float32Array(MW * MH); lastSafe = [P.x, P.y]; chs = { x: P.x - 80, y: P.y, on: false, t: 0, hc: 0, st: 0 };
    if (LL) {
      const rp = (i: number): number[] => [Math.round(LL.r[i][0]) * TS + 8, Math.round(LL.r[i][1]) * TS + 8];
      for (const k of Object.keys(LL.zn)) { const i = Number(k), p = rp(i); zones.push({ x: p[0], y: p[1], r: (LL.r[i][2] + 0.5) * TS, n: LL.zn[i], seen: false }); }
      if (LL.m === "rio" && LL.rv) { rvY0 = 2 * TS; rvY1 = (MH - 2) * TS; for (const rv of LL.rv) for (let x = rv[0]; x <= rv[1]; x++) { const n = 4, vy = 10 + ((x * 7) % 5) * 3; for (let i = 0; i < n; i++) logs.push({ x: x * TS + 8, y: rvY0 + (i * (rvY1 - rvY0)) / n + ((x * 37) % 50), h: 38, vy, c: (x + i) % 3 === 0 }); } }
      if (LL.cg) for (const i of LL.cg) { const p = rp(i); cages.push({ x: p[0], y: p[1], t: 0, cd: 0 }); }
      if (LL.hz) isl = LL.hz.map(rp);
      const sp2 = rp(LL.sec[1]); npcs.push({ x: sp2[0], y: sp2[1], k: LL.sec[0], done: false });
    }
    arena = { x: 0, y: 0, r: 0, st: 2, tiles: [], orig: [], wave: [], pend: [] };
    if (LL) {
      if (scLever.length) npcs.push({ x: scLever[0], y: scLever[1], k: "palanca", done: false });
      const ar = LL.r[LL.ar]; arena = { x: ar[0] * TS + 8, y: ar[1] * TS + 8, r: ar[2], st: 0, tiles: [], orig: [], wave: [], pend: [] };
    }
    ambs = []; cageG = null; if (NL[st.id]) initNew(st);
    rebuildFols();
    if (st.id === "tut") { tutStep = 0; tutMoved = 0; tutBlocks = 0; tutSwap = false; tutT = 0; tutTot = 0; tutPend = -1; tutPalmId = -1; P.wpn = 0; doveX = P.x + 60; doveY = P.y - 20; say("Sigue a la paloma blanca", 2); }
    else if (st.id === "mini") {
      codex("corteza"); relFlash = 0; relHold = false; relTaught = false;
      openDlg([l("J", "Crrrc... Huelo a plumas. Tú eres el cachorro de Iwia."), l("J", "Soy corteza y sombra. Nadie cruza a la Amazonía Alta."), l("E", "Suelta a esas aves. Voy a devolverle el canto a la selva."), l("N", "Escóndete tras los árboles: si te embiste y choca con uno, lo rompe y queda aturdido.")], () => { say("¡Vence al Emboscado de corteza!", 2.5); });
    } else {
      if (st.id === "b1") bigCard = "AMAZONÍA BAJA"; else if (st.id === "a1") bigCard = "AMAZONÍA ALTA"; else bigCard = "";
      bigT = bigCard ? 2.6 : 0;
      say(NL[st.id] ? NL[st.id].intro + T(" · C: recargar", " · Recargar") : st.n.replace(/^[0-9.]+ /, "") + " — sopla " + lc.n + " plumas", 3.2);
      if (st.id === "b1") relTip = 4; else relTip = 0; relFlash = 0; relHold = false; relTaught = false;
      const LT = NL[st.id]; if (LT && LT.tk) setTimeout(() => { if (scene === "top" && STAGES[stageI] === st && ov === "" && !exitOpen) sayQ(T(LT.tk, LT.tt), 5); }, 3300);
      if (amu()) codex("paloma"); if (R.birds.length) codex("aves"); if (st.id === "b2") codex("cueva"); if (st.id === "a2") codex("cascada");
      if (has("ermitano") && R.flags.indexOf("tipD") < 0) { R.flags.push("tipD"); setTimeout(() => sayB("El ermitaño te dio el dash: Espacio o Shift para esquivar", "El ermitaño te dio el Dash: toca Dash para esquivar", "jmp", 3.6), 8600); }
    }
    camX = clamp(P.x - W / 2, 0, MW * TS - W); camY = clamp(P.y - H / 2, 0, MH * TS - H);
  }
  function rebuildFols(): void { fols = R.birds.filter((s: Sp) => s === "halcon" || s === "eufonia" || s === "hoacin").map((sp: Sp, i: number) => ({ sp, x: P.x - 10 - i * 8, y: P.y - 20, fl: i, cd: 1 + i, tg: null })); }

  // ---------- combate top-down ----------
  function hitE(e: Ent, base: number, src: string, kx: number, ky: number, fc: boolean): void {
    if (e.dead) return;
    const crit = fc || Math.random() < critCh() + (e.mark > 0 ? 0.1 : 0);
    if (src === "d" || src === "n") rachaUp();
    const d = Math.max(1, Math.round(base * R.dmg * (crit ? critMul() : 1) * (e.mark > 0 ? 1.25 : 1) * (e.k === "guardian" && e.st === "r" ? 1.5 : 1)));
    e.hp -= d; e.fl = 0.08;
    const kb = e.k === "jaguar" ? 0.15 : e.k === "espinero" ? 0 : e.k === "guardian" ? 0.4 : 1;
    e.kx += kx * kb; e.ky += ky * kb;
    flo(e.x, e.y - 18, crit ? d + "!" : String(d), crit ? "#ffd21a" : "#f4ead8");
    if (crit) { stop = Math.max(stop, 0.05); shake = Math.max(shake, 2); tone(1200, 0.08, "square", 0.02, 400); }
    if (src === "d") { if (R.poison) e.pois = 3; if (R.burn) e.burn = 2; }
    if (src === "n") { stop = Math.max(stop, 0.035); if (R.bleed) e.bleed = 3; }
    burst(e.x, e.y - 6, 4, e.k === "espinero" ? "#5a8a3a" : "#3a2050", 60);
    tone(rnd(260, 340), 0.05, "square", 0.018, -120);
    if (e.hp <= 0) killE(e);
  }
  function dotHit(e: Ent, d: number, c: string): void { if (e.dead) return; e.hp -= d; flo(e.x, e.y - 14, String(Math.round(d)), c); if (e.hp <= 0) killE(e); }
  function killE(e: Ent): void {
    if (e.dead) return;
    e.dead = true; R.kills++;
    const xp: Record<EK, number> = { sombra: 6, murci: 5, espinero: 9, guardian: 16, jaguar: 120, lazo: 3 };
    gainExp(Math.round(xp[e.k] * (e.elite ? 1.6 : 1)));
    burst(e.x, e.y - 6, 14, "#1a1024", 90); burst(e.x, e.y - 6, 6, "#8a5ad0", 120);
    noise(0.2, 400, 2, 0.04);
    if (Math.random() < (e.k === "guardian" ? 0.6 : 0.2) && stageI !== 1) picks.push({ x: e.x, y: e.y, t: 0 });
    if (e.k === "jaguar") { bossDead = true; doneT = -1; shake = 10; for (const o of ents) if (!o.dead && o !== e) { o.dead = true; burst(o.x, o.y, 8, "#1a1024", 60); } say(T("¡Venciste al Emboscado de corteza! Ve a la jaula y ábrela con F", "¡Venciste al Emboscado de corteza! Ve a la jaula y toca Abrir"), 3.4); R.cht += 3; chtShow = 4; }
  }
  function shieldHit(x: number, y: number): boolean {
    if (P.sh3 <= 0 || !has("guacamayo")) return false;
    P.sh3--; P.shRg = 0; P.inv = 0.6; burst(x, y, 12, "#2a6ad8", 70); burst(x, y, 6, "#ffc21a", 60);
    flo(x, y - 20, P.sh3 ? "Escudo " + P.sh3 : "¡Escudo roto!", "#8ac8ff"); tone(700, 0.08, "triangle", 0.04, -300); return true;
  }
  function shieldRegen(dt: number): void { if (!has("guacamayo") || P.sh3 >= 3) return; P.shRg += dt; if (P.shRg > 12) { P.shRg = 0; P.sh3++; flo(P.x, P.y - 34, "Escudo " + P.sh3, "#8ac8ff"); } }
  function hurtP(d: number, sx: number, sy: number): boolean {
    if (P.inv > 0 || P.dash > 0) return false;
    if (STAGES[stageI].id === "tut") { P.inv = 0.7; flo(P.x, P.y - 30, "¡Cuidado!", "#ffd21a"); tone(220, 0.08, "square", 0.03, -60); return false; }
    if (shieldHit(P.x, P.y - 14)) return false;
    if (P.sh) { const a = Math.atan2(sy - P.y, sx - P.x), da = Math.abs(angD(a, Math.atan2(P.fy, P.fx))); if (da < 1.2) { P.sta -= 12 / R.shield; d *= 0.15; tone(320, 0.06, "square", 0.03, -100); burst(P.x + P.fx * 8, P.y - 10 + P.fy * 8, 5, "#d8b070", 60); if (d < 3) { P.inv = 0.25; return false; } } }
    d = Math.round(d * (has("mirlo") ? 0.75 : 1)); R.hp -= d; rachaReset(); P.inv = 0.7; shake = Math.max(shake, 4); hurtFl = 0.25; P.blow = false; stop = Math.max(stop, 0.04);
    flo(P.x, P.y - 30, "-" + d, "#ff5a4a"); tone(150, 0.18, "sawtooth", 0.05, -70);
    if (R.hp <= 0) { R.hp = 0; ov = "dead"; sT = 0; tone(110, 1, "sawtooth", 0.06, -60); }
    return true;
  }
  function aimDir(): number[] {
    if (mUsed > 0) return [P.fx, P.fy];
    let best: Ent | null = null, bd = 150;
    for (const e of ents) { if (e.dead) continue; const d = Math.hypot(e.x - P.x, e.y - P.y); if (d < bd) { bd = d; best = e; } }
    if (best) { const dx = best.x - P.x, dy = best.y - 4 - (P.y - 10), d = Math.hypot(dx, dy) || 1; return [dx / d, dy / d]; }
    if (scene === "top" && sw && !sw.on && Math.hypot(sw.x - P.x, sw.y - P.y) < 140) { const dx = sw.x - P.x, dy = sw.y - 8 - (P.y - 10), d = Math.hypot(dx, dy) || 1; return [dx / d, dy / d]; }
    return [P.fx, P.fy];
  }
  function attack(side: boolean): void {
    const a = side ? sideAim() : aimDir(), ax = a[0], ay = a[1];
    if (!side) { P.fx = ax; P.fy = ay; }
    const ox2 = P.x, oy2 = P.y - (side ? 16 : 12);
    if (P.wpn === 0) {
      if (P.ammo <= 0) { P.cd = 0.3; if (Math.abs(sT - P.dry) > 1.6) { P.dry = sT; flo(P.x, P.y - 34, "sin dardos", "#c9b48c"); } return; }
      P.ammo--; P.ammoT = -0.3; P.cd = 0.26 * atkM();
      projs.push({ x: ox2 + ax * 8, y: oy2 + ay * 8, vx: ax * 240, vy: ay * 240, dmg: 10, life: 0.9, foe: false, pierce: R.pierce, hits: [], k: 0 });
      tone(1400, 0.05, "triangle", 0.03, -700); noise(0.05, 3000, 2, 0.02);
      if (scene === "top" && tutStep === 1) tutMoved += 0;
    } else {
      P.cd = 0.42 * atkM(); P.slash = 0.14; P.slA = Math.atan2(ay, ax);
      noise(0.12, 1400, 1, 0.05); tone(300, 0.08, "triangle", 0.03, -150);
      const dmg = 22;
      if (side) { if (Math.hypot(iwFoot() - 40 - ox2, GR - 60 - oy2) < 60 || ox2 > iwFoot() - 80) hitIw(dmg, ox2 + ax * 20, oy2 + ay * 20, false, true); for (const r of rocks) if (Math.hypot(r.x - ox2, r.y - oy2) < 26) { r.y = 999; burst(ox2 + ax * 16, oy2, 6, "#a08060", 80); } }
      else {
        for (const e of ents) { if (e.dead) continue; const dx = e.x - P.x, dy = e.y - 6 - oy2, d = Math.hypot(dx, dy); if (d < 26 + e.r && Math.abs(angD(Math.atan2(dy, dx), P.slA)) < 1.05) hitE(e, dmg, "n", (dx / (d || 1)) * 120, (dy / (d || 1)) * 120, false); }
        for (const p of projs) if (p.foe && Math.hypot(p.x - P.x, p.y - oy2) < 24) { p.life = 0; burst(p.x, p.y, 4, "#c080ff", 50); }
      }
    }
  }
  function heal(n: number): void { const h = Math.min(R.maxHp - R.hp, n); R.hp += h; if (h > 0) flo(P.x, P.y - 34, "+" + Math.round(h), "#7cff7a"); burst(P.x, P.y - 12, 10, "#7cff7a", 50); }
  function eat(): void { if (P.eatCd > 0) return; if (R.cht <= 0) { say(T("No tienes chontaduros. Cosecha en las palmeras de chonta (G)", "No tienes chontaduros. Cosecha en las palmeras de chonta (toca Cosechar)"), 2.4); return; } if (R.hp >= R.maxHp) { say("Ya tienes la vida llena", 1.4); return; } R.cht--; chtShow = 3; P.eatCd = 1; heal(30); tone(660, 0.1, "sine", 0.04, 200); if (STAGES[stageI].id === "tut" && tutStep === 5) tutAte = true; }
  function startRel(): void { if (!manRel() || P.ammo >= R.ammoMax) return; P.ammo = R.ammoMax; relHold = false; relTaught = true; relFlash = 0.28; burst(P.x, P.y - 12, 8, "#ffd21a", 55); tone(880, 0.06, "square", 0.025, 200); tone(1175, 0.07, "square", 0.02, 0, 0.04); }
  // Yápankam: 3 usos libres en toda la partida (R.dove)
  function shortcut(): void {
    let tg: number[] = [exitX, exitY], bd = 1e9;
    for (const f of feas) if (!f.done) { const d = Math.hypot(f.x - P.x, f.y - P.y); if (d < bd) { bd = d; tg = [f.x, f.y]; } }
    const x0 = Math.floor(P.x / TS), y0 = Math.floor(P.y / TS), x1 = Math.floor(tg[0] / TS), y1 = Math.floor(tg[1] / TS), n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
    const mg = g2(mapC), ng = g2(miniC), open: number[] = []; trail = [];
    for (let i = 0; i <= n; i++) {
      const x = Math.round(x0 + ((x1 - x0) * i) / n), y = Math.round(y0 + ((y1 - y0) * i) / n); trail.push([x * TS + 8, y * TS + 8]);
      for (let dy = 0; dy <= 1; dy++) for (let dx = 0; dx <= 1; dx++) { const xx = x + dx, yy = y + dy, id = yy * MW + xx; if (xx > 1 && yy > 1 && xx < MW - 2 && yy < MH - 2 && solidT(M[id]) && M[id] !== 14 && M[id] !== 19 && M[id] !== 21) { M[id] = 1; open.push(id); mg.fillStyle = reg ? "#5a4a3a" : "#6a4a2a"; mg.fillRect(xx * TS, yy * TS, TS, TS); ng.fillStyle = "#8a6a3a"; ng.fillRect(xx, yy, 1, 1); } }
    }
    if (open.length) cans = cans.filter((c: Can) => open.indexOf(c.id) < 0);
  }
  function callDove(): void {
    if (!amu()) { say("Aún no tienes el amuleto de Yápankam", 1.8); return; }
    if (R.dove <= 0) { say("Ya llamaste a Yápankam tres veces", 2); return; }
    const side = scene === "side";
    R.dove--; P.pal = P.palMax = side ? 4 : 12;
    chirp("paloma"); tone(523, 0.6, "triangle", 0.05, 0); tone(659, 0.6, "triangle", 0.05, 0, 0.12); tone(784, 0.9, "triangle", 0.05, 0, 0.24); shake = 6;
    if (side) {
      heal(50); iw.stun = Math.max(iw.stun, 3); iw.st = "idle"; iw.t = 0; iw.dur = 3; shocks = []; rocks = []; sweeps = []; orbs = []; falls = []; marks = [];
      R.birds.forEach((s: Sp, i: number) => asts.push({ sp: s, x: -10 - i * 12, y: rnd(20, 80), t: -0.25 * i, heal: false, sy: 0 }));
      asts.push({ sp: "paloma", x: -10, y: 30, t: -0.5, heal: false, sy: 0 });
    } else {
      heal(40); projs = projs.filter((p: Proj) => !p.foe); chs.st = 5;
      for (const e of ents) { if (e.dead) continue; const d = Math.hypot(e.x - P.x, e.y - P.y); if (e.k === "lazo" && d < 240) killE(e); else if (d < 160) { e.stun = Math.max(e.stun, 4); hitE(e, e.k === "jaguar" ? 120 : 60, "a", 0, 0, false); } }
      tels.push({ x: P.x, y: P.y, r: 160, t: 0, max: -0.6, a: 0, len: 0 });
      if (npcs.some((n: Npc) => n.k === "cofre")) chestSeen = true;
      if (STAGES[stageI].k === "lvl") shortcut();
    }
    say(R.dove <= 0 ? "Yápankam te ayudó. Ya no te quedan llamadas." : R.dove === 1 ? "Yápankam te ayudó. Te queda 1 llamada." : "Yápankam te ayudó. Te quedan " + R.dove + " llamadas.", 3);
  }
  function revive(f: Fea): void {
    f.done = true; R.revived++; P.blow = false; flap();
    gainExp(20);
    { const cf = CUTF[STAGES[stageI].id] || 0; if (cf && feas.filter((q: Fea) => !q.opt).every((q: Fea) => q.done)) { R.revived += cf; gainExp(20 * cf); } }
    for (let i = 0; i < 26; i++) { const c = BC[f.sp][i % 3], a = rnd(0, 6.283), v = rnd(30, 120), lf = rnd(0.5, 1.1); parts.push({ x: f.x, y: f.y - 8, vx: Math.cos(a) * v, vy: Math.sin(a) * v - 30, life: lf, max: lf, c, s: 2, gr: 80 }); }
    tels.push({ x: f.x, y: f.y, r: 40, t: 0, max: -0.3, a: 0, len: 0 });
    flys.push({ k: f.sp, x: f.x, y: f.y - 8, vx: rnd(-30, 30), vy: -60, t: 1.6 });
    shake = 3; chirp(f.sp); tone(PEN[R.revived % 8] * 2, 0.6, "sine", 0.04, 0, 0.1);
    const nw: BK[] = STAGES[stageI].sp || [];
    if (f.sp === "perico" || f.sp === "paloma" || f.sp === "garza") say(`¡Un ${f.sp} vuelve a volar!`, 2);
    else if ((f.sp === "ermitano" || f.sp === "carpintero") && nw.indexOf(f.sp) >= 0 && !has(f.sp)) { grant(R, f.sp); R.flags.push("mg_" + f.sp); if (f.sp === "ermitano") { R.flags.push("tipD"); sayB("¡El ermitaño te dio el DASH ya mismo! Espacio o Shift: cruza el agua por el estrecho", "¡El ermitaño te dio el DASH ya mismo! Toca Dash: cruza el agua por el estrecho", "jmp", 4); } else say("¡El carpintero te da velocidad de ataque ya mismo!", 3.2); }
    else if (nw.indexOf(f.sp) >= 0 && !has(f.sp)) say(`¡${AB[f.sp].n} revivió! Al final del nivel te dará: ${AB[f.sp].a}`, 3.4);
    else say(`¡Un ${AB[f.sp].n.toLowerCase()} vuelve a volar!`, 2);
    if (feas.filter((q: Fea) => !q.opt).every((q: Fea) => q.done) && scene === "top" && STAGES[stageI].k === "lvl" && !exitOpen && (!NL[STAGES[stageI].id] || nlReady())) { exitOpen = true; setTimeout(() => sayQ("¡El sendero de luz se abrió! Sigue la flecha hasta la salida", 3.2), 1200); }
  }

  function talkNpc(n: Npc): void {
    if (n.done) return;
    if ((n.k === "cofre" || n.k === "jaula") && sw && !sw.on && LV[STAGES[stageI].id]) { if (arena.st === 1) return; say(T("Sellado por espinas de Iwia: dispara al ojo de piedra con la cerbatana", "Sellado por espinas de Iwia: toca Atacar mirando al ojo de piedra"), 3); return; }
    n.done = true;
    if (n.k === "garza") {
      openDlg([l("G", "Etsa... Iwia me lastimó el ala. Llevo días sin comer."), { w: "G", t: "¿Me ayudarás?", ch: ["Darle un chontaduro", "Preguntarle por Iwia", "Seguir mi camino"] }], () => { /* */ }, (c: number): Line[] => {
        if (c === 0) { if (R.cht > 0) { R.cht--; chtShow = 3; gainExp(30); R.flags.push("garza"); feas.push({ x: n.x + 22, y: n.y + 4, sp: "guacamayo", done: false, prog: 0, opt: true }); return [l("G", "¡Gracias! Te diré un secreto: escondí una pluma de guacamayo. Está aquí, a mi lado."), l("N", "Ganaste 30 de EXP y una pluma extra.")]; } return [l("G", "No tienes chontaduros... Cosecha en las palmeras de chonta " + T("con G", "tocando Cosechar") + ". Igual, gracias.")]; }
        if (c === 1) { gainExp(10); return [l("G", "Iwia vive en lo alto de la Amazonía. Sus sirvientes le temen al canto de las aves."), l("G", "Mientras más aves revivas, más te ayudarán contra él.")]; }
        return [l("E", "Lo siento, tengo prisa."), l("G", "...Entiendo. Cuídate, Etsa.")];
      });
    } else if (n.k === "altar") {
      openDlg([l("A", "Este es un lugar de los antiguos. Aquí se guarda la memoria de tu pueblo."), { w: "A", t: "¿Qué buscas aquí, joven?", ch: ["Honrar el lugar en silencio", "Buscar algo de valor", "Preguntar por la historia del lugar"] }], () => codex("tzantza"), (c: number): Line[] => {
        if (c === 0) { applyPerk("hp"); return [l("A", "Tu respeto te honra. Que tu Tantar te proteja."), l("N", "Bendición: +20 de vida máxima.")]; }
        if (c === 1) { R.cht += 4; chtShow = 4; for (let i = 0; i < 4; i++) { const s = freeSpot(60, 120); if (s) ents.push(mkEnt("sombra", s[0], s[1])); } return [l("A", "Quien viene a saquear no entiende nada..."), l("N", "Encontraste 4 chontaduros, pero las sombras despertaron.")]; }
        gainExp(25); return [l("A", "Aquí los antiguos recordaban a sus guerreros y sus ritos, como el de la tzantza."), l("A", "Escucha con respeto. Es parte de la historia de tu pueblo.")];
      });
    } else if (n.k === "cofre") { chestSeen = true; R.cht += 3; chtShow = 4; gainExp(25); burst(n.x, n.y - 6, 16, "#ffd21a", 80); tone(523, 0.12, "triangle", 0.05, 0); tone(784, 0.2, "triangle", 0.05, 0, 0.1); say("¡Cofre secreto! +3 chontaduros y 25 EXP", 2.6);
    } else if (n.k === "palanca") { openShortcut();
    } else if (n.k === "jaula") { R.cht += 2; chtShow = 4; gainExp(30); heal(25); flys.push({ k: "perico", x: n.x, y: n.y - 10, vx: rnd(-30, 30), vy: -60, t: 1.8 }); chirp("perico"); burst(n.x, n.y - 10, 14, "#7cff7a", 70); say("¡Liberaste a un perico atrapado! +2 chontaduros, +30 EXP y te cura", 3);
    } else if (n.k === "paloma") { completeStage(); }
  }

  const TUT_MIN = [6, 6, 6.5, 6.5, 6, 6, 7]; const TUT_MAX = [13, 14, 15, 14, 14, 13, 16]; let tutPicked = false, tutAte = false; let tutPend = -1, tutWait = 0;
  function tutClear(): void { for (const e of ents) if (!e.dead) { e.dead = true; burst(e.x, e.y - 6, 10, "#1a1024", 70); } }
  function tutGo(n: number): void {
    tutStep = n; tutT = 0; tutBlocks = 0;
    const fx = tutAh(70);
    if (n === 1) { const e = mkEnt("sombra", fx, P.y); e.hp = e.max = 4; e.spd = 0; ents.push(e); }
    else if (n === 2) { tutSwap = P.wpn === 1; const e = mkEnt("sombra", tutAh(50), P.y); e.hp = e.max = 4; e.spd = 0; ents.push(e); }
    else if (n === 3) { const e = mkEnt("espinero", fx, P.y); e.hp = e.max = 999; e.cd = 0.5; ents.push(e); codex("tantar"); }
    else if (n === 4) { feas.push({ x: tutAh(36), y: P.y, sp: "perico", done: false, prog: 0, opt: false }); }
    else if (n === 5) {
      tutPicked = false; tutAte = false; P.eatCd = 0; R.hp = Math.min(R.hp, Math.round(R.maxHp * 0.7));
      const fx = tutAh(70); picks.push({ x: fx, y: P.y, t: 0 });
      if (tutPalmId < 0) {
        const tx0 = Math.floor(fx / TS), ty0 = Math.floor(P.y / TS) - 1;
        const spots = [[tx0 + 1, ty0], [tx0, ty0], [tx0 - 1, ty0], [tx0, ty0 - 1], [tx0, ty0 + 2]];
        for (let i = 0; i < spots.length; i++) {
          const x = spots[i][0], y = spots[i][1];
          if (x > 1 && y > 1 && x < MW - 2 && y < MH - 2 && M[y * MW + x] === 0) { M[y * MW + x] = 6; paintT(x, y, true); tutPalmId = y * MW + x; break; }
        }
      }
    }
    else if (n === 6) { npcs.push({ x: (MW - 4) * TS, y: P.y, k: "paloma", done: false }); }
  }
  function tutDone(n: number): void { tutPend = n; tutWait = 1.8; const ok = tutT <= TUT_MAX[tutStep]; flo(P.x, P.y - 32, ok ? "¡Bien hecho!" : "¡Sigamos!", ok ? "#7cff7a" : "#9ad0ff"); tone(660, 0.07, "triangle", 0.04, 0); tone(990, 0.1, "triangle", 0.04, 0, 0.07); burst(P.x, P.y - 14, 8, "#fff6c8", 50); }
  function tutAh(d: number): number { return P.x + d <= (MW - 3) * TS ? P.x + d : P.x - d; }
  function tutSkip(): void { R.hp = R.maxHp; picks.length = 0; tutClear(); for (const f of feas) f.done = true; for (const k of ["nanki", "tantar"]) codex(k); say("Tutorial saltado", 1.5); completeStage(); }
  function updTut(dt: number): void {
    tutTot += dt;
    if (tutPend >= 0) { tutWait -= dt; if (tutWait <= 0) { const n = tutPend; tutPend = -1; tutGo(n); } return; }
    tutT += dt;
    const alive = ents.filter((e: Ent) => !e.dead).length, ready = tutT >= TUT_MIN[tutStep], late = tutT > TUT_MAX[tutStep];
    // no avanza hasta un tiempo mínimo de lectura; si no hace la acción, avanza al llegar a TUT_MAX
    if (tutStep === 0 && ((ready && tutMoved > 50) || late)) tutDone(1);
    else if (tutStep === 1 && ((ready && alive === 0) || late)) { tutClear(); tutDone(2); }
    else if (tutStep === 2 && ((ready && tutSwap && alive === 0) || late)) { tutClear(); tutDone(3); }
    else if (tutStep === 2 && ready && alive === 0) { const e = mkEnt("sombra", tutAh(50), P.y); e.hp = e.max = 4; e.spd = 0; ents.push(e); say("Primero cambia al Nanki", 1.5); }
    else if (tutStep === 3 && ((ready && tutBlocks >= 1) || late)) { tutClear(); tutDone(4); }
    else if (tutStep === 4 && ((ready && feas.length && feas.every((f: Fea) => f.done)) || late)) { for (const f of feas) if (!f.done) revive(f); tutDone(5); }
    else if (tutStep === 5 && ((ready && tutAte) || late)) { picks.length = 0; if (!tutAte && R.flags.indexOf("tutFull") < 0) R.flags.push("tutFull"); tutDone(6); }
    else if (tutStep === 6 && late) { completeStage(); return; }
    const pal = tutStep === 6 ? npcs.find((n: Npc) => n.k === "paloma") : null;
    const tx2 = pal ? pal.x : P.x + 50, ty2 = pal ? pal.y - 14 : P.y - 22;
    doveX += (tx2 - doveX) * Math.min(1, dt * 3); doveY += (ty2 - doveY) * Math.min(1, dt * 3);
  }

  function updTop(dt: number): void {
    R.time += dt;
    let ix = 0, iy = 0;
    if (kd("KeyA", "ArrowLeft")) ix--; if (kd("KeyD", "ArrowRight")) ix++; if (kd("KeyW", "ArrowUp")) iy--; if (kd("KeyS", "ArrowDown")) iy++;
    if (tJ.on && Math.hypot(tJ.x, tJ.y) > 0.22) { ix = tJ.x; iy = tJ.y; }
    const il = Math.hypot(ix, iy); if (il > 0) { ix /= il; iy /= il; }
    if (mUsed > 0) { const ax = mx + camX - P.x, ay = my + camY - (P.y - 12), al = Math.hypot(ax, ay) || 1; P.fx = ax / al; P.fy = ay / al; }
    else if (il > 0) { P.fx = ix; P.fy = iy; }
    P.cd -= dt; P.dashCd -= dt; P.inv -= dt; P.speedT -= dt; P.orb -= dt; P.eatCd -= dt; P.slash -= dt; P.ab[0] -= dt; P.ab[1] -= dt; P.anim += dt; P.pal -= dt; shieldRegen(dt);
    if (!manRel()) { P.ammoT += dt; if (P.ammoT > 0.55 * atkM() && P.ammo < R.ammoMax) { P.ammo++; P.ammoT = 0; } }
    P.sh = (mR || kd("KeyK")) && P.sta > 4 && P.dash <= 0;
    if (P.sh && !P.shW) P.shT = 0; P.shW = P.sh; P.shT += dt;
    P.sta = P.sh ? Math.max(0, P.sta - (10 * dt) / R.shield) : Math.min(100, P.sta + 28 * dt);
    const colP = has("ermitano");
    if (pr("Space", "ShiftLeft", "ShiftRight") && !colP && sT - P.lock > 2.5 && STAGES[stageI].id !== "tut") { P.lock = sT; say("Aún no tienes dash: te lo dará el ermitaño (nivel 2)", 2.2); }
    if (pr("Space", "ShiftLeft", "ShiftRight") && colP && P.dashCd <= 0 && !P.blow) { P.ddx = il > 0 ? ix : P.fx; P.ddy = il > 0 ? iy : P.fy; P.dash = 0.16; P.dashCd = 0.85 * R.dashMul * (colP ? 0.7 : 1); P.inv = Math.max(P.inv, 0.2); tone(900, 0.1, "sine", 0.03, 700); noise(0.12, 2000, 1, 0.03); }
    if (pr("KeyQ") || wheel !== 0) { P.wpn = 1 - P.wpn; tone(P.wpn ? 400 : 800, 0.06, "square", 0.02, 0); if (P.wpn === 1) { codex("nanki"); tutSwap = true; } }
    if (pr("KeyZ")) eat();
    if (manRel() && pr("KeyC")) startRel();
    if (manRel() && P.ammo <= 0 && !relTaught) relHold = true;
    if (relHold && touchOn) { hlB = "rel"; hlT = Math.max(hlT, 0.3); }
    if (pr("KeyV")) callDove();
    // E: hablar / cosechar / soplar
    let nearF: Fea | null = null;
    for (const f of feas) if (!f.done && Math.hypot(f.x - P.x, f.y - P.y) < 14) nearF = f;
    // E: solo hablar · F: abrir (cofres y jaula) · G: cosechar chontaduro
    const isOpen = (n: Npc): boolean => n.k === "cofre" || n.k === "jaula" || n.k === "palanca";
    const nearN = (pred: (n: Npc) => boolean): Npc | null => { for (const n of npcs) if (!n.done && pred(n) && Math.hypot(n.x - P.x, n.y - P.y) < 26) return n; return null; };
    const nearPalm = (): boolean => cans.some((c: Can) => c.palm && c.id !== tutPalmId && harvested.indexOf(c.id) < 0 && Math.hypot(c.x - P.x, c.y + 12 - P.y) < 22);
    const nearCage = (): boolean => !!cageG && !cageG.open && Math.hypot(cageG.x - P.x, cageG.y - P.y) < 40;
    const keyTip = (kb: string, tt: string, b: string): void => { if (sT - P.lock > 1.6) { P.lock = sT; sayB(kb, tt, b, 2.2); } };
    if (pr("KeyE")) {
      const n = nearN((q: Npc) => !isOpen(q));
      if (n) { talkNpc(n); return; }
      if (nearN(isOpen) || nearCage()) keyTip("E es para hablar. Para abrir, pulsa F", "Para abrir, toca Abrir", "f");
      else if (nearPalm()) keyTip("E es para hablar. Para cosechar, pulsa G", "Para cosechar, toca Cosechar", "g");
      else if (nearF) keyTip("E es para hablar. Para revivir el ave, mantén R", "Para revivir el ave, mantén Revivir", "rv");
    }
    if (pr("KeyF")) {
      const n = nearN(isOpen);
      if (n) { talkNpc(n); return; }
      if (nearCage() && cageG) { if (bossDead) cageG.req = true; }
      else if (nearN((q: Npc) => !isOpen(q))) keyTip("F es para abrir. Para hablar, pulsa E", "Para hablar, toca Hablar", "e");
      else if (nearPalm()) keyTip("F es para abrir. Para cosechar, pulsa G", "Para cosechar, toca Cosechar", "g");
    }
    if (pr("KeyG")) {
      let hv = false;
      for (const c of cans) if (c.palm && c.id !== tutPalmId && harvested.indexOf(c.id) < 0 && Math.hypot(c.x - P.x, c.y + 12 - P.y) < 22) { hv = true; harvested.push(c.id); R.cht += 2; chtShow = 4; flo(c.x, c.y, "+2 chontaduro", "#ff8a4a"); codex("chonta"); tone(700, 0.1, "sine", 0.04, 300); noise(0.12, 1400, 1.2, 0.03); }
      if (!hv && (nearN(isOpen) || nearCage())) keyTip("G es para cosechar. Para abrir, pulsa F", "Para abrir, toca Abrir", "f");
      else if (!hv && nearN((q: Npc) => !isOpen(q))) keyTip("G es para cosechar. Para hablar, pulsa E", "Para hablar, toca Hablar", "e");
    }
    // R (mantener): soplar la pluma y revivir al ave
    if (kd("KeyR") && nearF && P.dash <= 0) {
      P.blow = true; nearF.prog += dt / 1.2;
      if (Math.random() < 0.6) parts.push({ x: P.x, y: P.y - 18, vx: (nearF.x - P.x) * 2 + rnd(-10, 10), vy: (nearF.y - P.y) * 2 - 10, life: 0.4, max: 0.4, c: "#e8f4ff", s: 1, gr: -20 });
      if (Math.floor(nearF.prog * 6) !== Math.floor((nearF.prog - dt / 1.2) * 6)) noise(0.2, 900 + nearF.prog * 900, 1.2, 0.04);
      if (nearF.prog >= 1) revive(nearF);
    } else { P.blow = false; for (const f of feas) if (!f.done) f.prog = Math.max(0, f.prog - dt); }
    // movimiento
    const water = tileAt(P.x, P.y) === 2;
    const sp = 72 * spdM() * (P.speedT > 0 ? 1.5 : 1) * (P.sh ? 0.5 : 1) * (water ? 0.6 : 1) * (tileAt(P.x, P.y) === 10 ? 0.68 : 1) * (tileAt(P.x, P.y) === 20 ? 0.75 : 1);
    let vx = P.blow ? 0 : ix * sp, vy = P.blow ? 0 : iy * sp; footstep(dt, (vx !== 0 || vy !== 0) && P.dash <= 0);
    if (P.dash > 0) { P.dash -= dt; vx = P.ddx * 250; vy = P.ddy * 250; if (Math.random() < 0.8) parts.push({ x: P.x, y: P.y - 12, vx: 0, vy: 0, life: 0.2, max: 0.2, c: colP ? "#2fd39a" : "#e8e0d0", s: 2, gr: 0 }); }
    if (trapT > 0) { trapT -= dt; vx = 0; vy = 0; P.dash = 0; }
    const ox = P.x, oy = P.y;
    passLog = P.dash > 0; moveC(P, vx * dt, vy * dt, 4); passLog = false;
    if (P.dash <= 0 && boxHit(P.x, P.y, 4) && tileAt(P.x, P.y) === 21) P.dash = 0.03; // no quedarse dentro de un tronco al terminar el dash
    updMech(dt); updNew(dt);
    tutMoved += Math.hypot(P.x - ox, P.y - oy); P.moving = il > 0 && !P.blow;
    if (water && P.moving && Math.random() < 0.2) parts.push({ x: P.x + rnd(-5, 5), y: P.y, vx: rnd(-10, 10), vy: -10, life: 0.4, max: 0.4, c: "#a8c8d0", s: 1, gr: 30 });
    if ((mL || kd("KeyJ")) && P.cd <= 0 && !P.blow && !P.sh) attack(false);
    // enemigos
    for (const e of ents) if (!e.dead) updEnt(e, dt);
    ents = ents.filter((e: Ent) => !e.dead);
    // proyectiles
    for (const p of projs) {
      p.x += p.vx * dt; p.y += p.vy * dt; p.life -= dt;
      if (!p.foe && sw && !sw.on && Math.floor((p.y + 8) / TS) * MW + Math.floor(p.x / TS) === sw.i) { p.life = 0; hitSw(); continue; }
      { const tt = tileAt(p.x, p.y + 8); if (solidAt(p.x, p.y + 8) && tt !== 21 && !(p.k === 2 && tt === 19)) { p.life = 0; burst(p.x, p.y, 3, "#a08060", 40); continue; } }
      if (p.foe) {
        if (P.orb > 0) for (let k = 0; k < 5; k++) { const a = P.orbA + (k * 6.283) / 5; if (Math.hypot(P.x + Math.cos(a) * 18 - p.x, P.y - 12 + Math.sin(a) * 12 - p.y) < 6) { p.life = 0; burst(p.x, p.y, 4, "#ffd21a", 50); } }
        if (p.life > 0 && Math.hypot(p.x - P.x, p.y - (P.y - 10)) < 7) {
          const a = Math.atan2(p.y - P.y, p.x - P.x);
          if (P.sh && Math.abs(angD(a, Math.atan2(P.fy, P.fx))) < 1.3) {
            tutBlocks++; P.sta -= 8 / R.shield; tone(500, 0.06, "square", 0.03, -200);
            if (P.shT < 0.3) { p.foe = false; p.vx = -p.vx * 1.6; p.vy = -p.vy * 1.6; p.life = 1; p.dmg = 20; flo(P.x, P.y - 30, "¡Parada!", "#ffd21a"); stop = 0.05; } else { p.life = 0; burst(p.x, p.y, 5, "#d8b070", 50); }
          } else { p.life = 0; hurtP(p.dmg, p.x, p.y); }
        }
      } else {
        for (const e of ents) {
          if (e.dead || p.life <= 0 || p.hits.indexOf(e) >= 0) continue;
          const ey = e.k === "murci" ? e.y - 14 : e.y - 6;
          if (Math.hypot(e.x - p.x, ey - p.y) < e.r + 3) { p.hits.push(e); hitE(e, p.dmg, "d", p.vx * 0.3, p.vy * 0.3, false); if (p.pierce > 0) p.pierce--; else p.life = 0; }
        }
      }
    }
    projs = projs.filter((p: Proj) => p.life > 0);
    // aves del grupo
    P.orbA += dt * 5;
    if (P.orb > 0) for (const e of ents) { if (e.dead || e.oc > 0) continue; for (let k = 0; k < 5; k++) { const a = P.orbA + (k * 6.283) / 5; if (Math.hypot(P.x + Math.cos(a) * 18 - e.x, P.y - 12 + Math.sin(a) * 12 - (e.y - 6)) < e.r + 4) { hitE(e, 6 * R.birdDmg, "b", 0, 0, false); e.oc = 0.4; break; } } }
    for (const e of ents) e.oc -= dt;
    fols.forEach((b: Fol, i: number) => {
      b.fl += dt * 16; b.cd -= dt;
      if (b.sp !== "halcon") { // eufonia (cura) y hoacín (frena) acompañan a Etsa
        const a = P.anim * 1.2 + i * 2.1, gx = P.x + Math.cos(a) * 14, gy = P.y - 28 + Math.sin(a) * 5; b.x += (gx - b.x) * Math.min(1, dt * 5); b.y += (gy - b.y) * Math.min(1, dt * 5);
        if (b.sp === "eufonia" && b.cd <= 0 && R.hp < R.maxHp * 0.8) { b.cd = 8; heal(8); chirp("eufonia"); }
        return;
      }
      if (b.tg && (b.tg.dead || Math.hypot(b.tg.x - P.x, b.tg.y - P.y) > 130)) b.tg = null;
      if (!b.tg && b.cd <= 0) { let bd = 100; for (const e of ents) { const d = Math.hypot(e.x - P.x, e.y - P.y); if (!e.dead && d < bd) { bd = d; b.tg = e; } } if (!b.tg) b.cd = 0.4; }
      const a = P.anim * 1.6 + i * 3.1, gx = b.tg ? b.tg.x : P.x + Math.cos(a) * 16, gy = b.tg ? b.tg.y - 8 : P.y - 26 + Math.sin(a) * 6;
      b.x += (gx - b.x) * Math.min(1, dt * (b.tg ? 8 : 5)); b.y += (gy - b.y) * Math.min(1, dt * (b.tg ? 8 : 5));
      if (b.tg && Math.hypot(b.x - b.tg.x, b.y - (b.tg.y - 8)) < 6) { hitE(b.tg, 8 * R.birdDmg, "b", 0, 0, false); b.tg = null; b.cd = 1.1; }
    });
    // recoger chontaduro
    for (const p of picks) { p.t += dt; if (Math.hypot(p.x - P.x, p.y - P.y) < 12) { p.t = -99; R.cht++; chtShow = 3; tutPicked = true; tone(880, 0.08, "sine", 0.04, 300); codex("chonta"); } }
    picks = picks.filter((p: { t: number }) => p.t >= 0 && p.t < 20);
    // aparición de enemigos
    if (lc.cap > 0 && !exitOpen && arena.st !== 1) { spawnT -= dt; if (spawnT <= 0) { spawnT = lc.rate; if (ents.filter((o: Ent) => o.k !== "lazo").length < lc.cap) { const s = lc.mech === "ceibo" ? spawnAbove() : freeSpot(170, 260); if (s) { ents.push(mkEnt(pick(lc.mix), s[0], s[1])); burst(s[0], s[1] - 6, 10, "#2a1040", 50); } } } }
    if (STAGES[stageI].id === "tut") { if (pr("Tab")) { tutSkip(); return; } updTut(dt); }
    if (!chestSeen) for (const n of npcs) if (n.k === "cofre" && Math.hypot(n.x - P.x, n.y - P.y) < 48) chestSeen = true;
    if (exitOpen && Math.hypot(exitX - P.x, exitY - P.y) < 14) { tone(523, 0.3, "triangle", 0.05, 0); tone(784, 0.4, "triangle", 0.05, 0, 0.15); completeStage(); return; }
    if (doneT > 0) { doneT -= dt; if (doneT <= 0) completeStage(); }
    for (const t of tels) t.t += dt;
    tels = tels.filter((t: Tel) => (t.max < 0 ? t.t < -t.max : t.t < t.max));
    for (const f of flys) { f.t -= dt; f.x += f.vx * dt; f.y += f.vy * dt; f.vy -= 30 * dt; }
    flys = flys.filter((f: Fly) => f.t > 0);
    camX += (clamp(P.x - W / 2, 0, MW * TS - W) - camX) * Math.min(1, dt * 8); camY += (clamp(P.y - 10 - H / 2, 0, MH * TS - H) - camY) * Math.min(1, dt * 8);
  }

  // Emboscado de corteza: destino del camuflaje, largo de la lengua y árboles rotos
  const corT = new WeakMap<Ent, number[]>(), corL = new WeakMap<Ent, number>();
  function breakTree(e: Ent): void {
    const cx0 = Math.floor((e.x + e.ax * 14) / TS), cy0 = Math.floor((e.y + e.ay * 14) / TS), ids: number[] = [];
    for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) { const x = cx0 + dx, y = cy0 + dy, i = y * MW + x; if (x > 2 && y > 6 && x < MW - 3 && y < MH - 3 && M[i] === 3) { M[i] = 0; ids.push(i); for (let k = 0; k < 18; k++) parts.push({ x: x * TS + 8, y: y * TS + 4, vx: rnd(-90, 90), vy: rnd(-110, -20), life: 0.8, max: 0.8, c: pick(["#6a4424", "#3e2614", "#8a6038", "#4a8a30"]), s: 2, gr: 220 }); } }
    if (ids.length) { cans = cans.filter((c: Can) => ids.indexOf(c.id) < 0); repaint(ids); noise(0.5, 500, 0.8, 0.07); flo(e.x, e.y - 34, "¡Rompió un árbol!", "#e0b048"); }
  }
  function drawCorteza(x: number, y: number, e: Ent | null, wh: boolean): void {
    const st = e ? e.st : "", f = e && (st === "lunge" || st === "lw" || st === "tw" || st === "tongue") ? (e.ax < 0 ? -1 : 1) : e && P.x < e.x ? -1 : 1;
    const B = wh ? "#fff" : "#6a4424", D = wh ? "#fff" : "#3e2614", Hh = wh ? "#fff" : "#8a6038", G1 = wh ? "#fff" : "#4a8a30", G2 = wh ? "#fff" : "#7ac04a", K = wh ? "#fff" : "#24140a";
    const step = st === "lunge" || st === "camo" ? Math.sin(sT * 24) : Math.sin(sT * 6) * 0.5, jaw = st === "bw" || st === "tw" || st === "tongue" ? 3 : 1;
    g.save(); g.translate(R0(x), R0(y)); g.scale(f, 1);
    // cola en espiral
    for (let k = 0; k < 26; k++) { const a = k * 0.42, rr = 8 - k * 0.27, px = -26 + Math.cos(a + 3.2) * rr, py = -19 + Math.sin(a + 3.2) * rr; rect(R0(px), R0(py), 2, 2, k % 5 === 0 ? D : B); }
    rect(-24, -15, 8, 3, B); rect(-20, -14, 4, 2, D);
    // patas del fondo
    rect(-9, -11, 3, 7 + R0(step), D); rect(3, -11, 3, 7 - R0(step), D);
    // cuerpo de corteza
    rect(-17, -21, 29, 11, K); rect(-16, -20, 27, 9, B); rect(-15, -21, 23, 2, Hh); rect(-14, -12, 23, 2, D);
    for (const cx2 of [-12, -6, 0, 6]) { rect(cx2, -19, 1, 4, D); rect(cx2 + 1, -16, 1, 3, D); }
    // púas del lomo
    for (const sx of [-13, -7, -1, 5]) { rect(sx, -24, 2, 3, Hh); rect(sx, -26, 1, 2, D); }
    // musgo y lianas
    rect(-15, -22, 9, 2, G1); rect(-5, -23, 7, 1, G2); rect(3, -22, 5, 1, G1); rect(-9, -20, 1, 9, G1); rect(-3, -19, 1, 6, G2); rect(-22, -16, 5, 1, G1); rect(-25, -21, 1, 4, G1);
    // cabeza con cresta
    rect(10, -25, 15, 14, K); rect(11, -24, 13, 12, B); rect(11, -24, 13, 2, Hh); rect(12, -29, 8, 4, B); rect(13, -32, 2, 3, Hh); rect(17, -31, 2, 2, Hh); rect(20, -28, 2, 3, D);
    // ojo amarillo (brilla al preparar un ataque)
    const ey = st === "lw" || st === "tw" || st === "bw" ? "#fff6a0" : "#ffd21a"; rect(17, -22, 5, 4, K); rect(18, -21, 3, 2, wh ? "#fff" : ey); rect(19, -21, 1, 2, K);
    // boca con dientes
    rect(13, -15, 12, 2 + jaw, K); for (let k = 0; k < 5; k++) { rect(14 + k * 2, -15, 1, 2, "#f4ead8"); rect(15 + k * 2, -14 + jaw, 1, 2, "#f4ead8"); }
    // patas de adelante con garras
    rect(-14, -11, 3, 7 - R0(step), B); rect(-16, -4, 7, 2, D); rect(-16, -3, 1, 2, "#e8dcc0"); rect(-12, -3, 1, 2, "#e8dcc0");
    rect(8, -11, 3, 7 + R0(step), B); rect(6, -4, 7, 2, D); rect(6, -3, 1, 2, "#e8dcc0"); rect(11, -3, 1, 2, "#e8dcc0");
    g.restore();
    if (e && st === "tongue") { const L = corL.get(e) || 0, x0 = x + e.ax * 14, y0 = y - 10 + e.ay * 6; g.strokeStyle = "#e85a8a"; g.lineWidth = 2; g.beginPath(); g.moveTo(x0, y0); g.lineTo(x0 + e.ax * L, y0 + e.ay * L); g.stroke(); rect(R0(x0 + e.ax * L) - 2, R0(y0 + e.ay * L) - 2, 4, 4, "#ff8ab0"); }
  }
  function updEnt(e: Ent, dt: number): void {
    e.t += dt; e.fl -= dt; e.cd -= dt; e.hc -= dt; e.mark -= dt;
    if (e.pois > 0 || e.bleed > 0 || e.burn > 0) { e.dot += dt; if (e.dot >= 0.5) { e.dot = 0; if (e.pois > 0) dotHit(e, 1.5 + 1.5 * R.poison, "#8cff5a"); if (e.bleed > 0) dotHit(e, 4, "#ff5050"); if (e.burn > 0) dotHit(e, 4, "#ffa030"); } e.pois -= dt; e.bleed -= dt; e.burn -= dt; if (e.dead) return; }
    const dx = P.x - e.x, dy = P.y - e.y, d = Math.hypot(dx, dy) || 1, ux = dx / d, uy = dy / d;
    let mvx = 0, mvy = 0, dmg = 10;
    const ph2 = e.hp < e.max / 2;
    if (e.stun > 0) e.stun -= dt;
    else if (e.k === "sombra") { if (d < 220) { mvx = ux * e.spd; mvy = uy * e.spd; } }
    else if (e.k === "murci") {
      dmg = 8;
      if (e.st === "w") { if (e.t > 0.45) { e.st = "s"; e.t = 0; } }
      else if (e.st === "s") { mvx = e.ax * 150; mvy = e.ay * 150; if (e.t > 0.35) { e.st = ""; e.t = 0; e.cd = rnd(1.6, 2.6); } }
      else { if (d < 200) { const w = Math.sin(e.t * 4) * 40; mvx = ux * e.spd - uy * w; mvy = uy * e.spd + ux * w; } if (d < 90 && e.cd <= 0) { e.st = "w"; e.t = 0; e.ax = ux; e.ay = uy; } }
    } else if (e.k === "espinero") {
      if (e.st === "w") { if (e.t > 0.6) { const n = reg ? 3 : 1, a0 = Math.atan2(P.y - 10 - (e.y - 8), dx); for (let i = 0; i < n; i++) { const a = a0 + (i - (n - 1) / 2) * 0.3; projs.push({ x: e.x, y: e.y - 8, vx: Math.cos(a) * 90, vy: Math.sin(a) * 90, dmg: 10 * (reg ? 1.3 : 1), life: 2.2, foe: true, pierce: 0, hits: [], k: nlShoot(e) === 2 ? 2 : 1 }); } e.st = ""; e.cd = stageI === 1 ? 1.4 : rnd(2, 2.8); tone(500, 0.08, "square", 0.02, -200); } }
      else if (d < 150 && e.cd <= 0 && nlShoot(e) > 0) { e.st = "w"; e.t = 0; }
    } else if (e.k === "guardian") {
      dmg = 12;
      if (e.st === "w") { if (e.t > 0.8) { e.st = "c"; e.t = 0; thud(0.05); } }
      else if (e.st === "c") { dmg = 20; mvx = e.ax * 170; mvy = e.ay * 170; if (e.t > 0.45) { e.st = "r"; e.t = 0; } }
      else if (e.st === "r") { if (e.t > 0.9) e.st = ""; }
      else { if (d < 170) { mvx = ux * e.spd; mvy = uy * e.spd; } if (d < 80 && e.cd <= 0) { e.st = "w"; e.t = 0; e.ax = ux; e.ay = uy; e.cd = 3; tels.push({ x: e.x, y: e.y, r: 0, t: 0, max: 0.8, a: Math.atan2(uy, ux), len: 80 }); } }
    } else if (e.k === "lazo") {
      // monstruito azul: patrulla en forma de infinito alrededor de su pluma; persigue si te acercas o soplas
      dmg = 8;
      const tA = e.t * (1.1 + e.ph * 0.25), gx = e.ax + Math.sin(tA) * 26, gy = e.ay + Math.sin(tA * 2) * 12;
      if (e.st !== "c" && e.cd <= 0 && (d < 56 || (P.blow && d < 130))) e.st = "c";
      if (e.st === "c") { mvx = ux * e.spd * 1.7; mvy = uy * e.spd * 1.7; if (d > 120 || Math.hypot(e.x - e.ax, e.y - e.ay) > 150) { e.st = ""; e.cd = 1.5; } }
      else { mvx = (gx - e.x) * 3; mvy = (gy - e.y) * 3; }
    } else {
      // Emboscado de corteza (mini jefe, invento del juego). Por dentro sigue siendo el tipo "jaguar".
      dmg = 14;
      if (e.st === "" || e.st === "stalk") {
        e.st = "stalk"; const tan = Math.sin(e.t * 0.7) > 0 ? 1 : -1;
        mvx = -uy * tan * e.spd + ux * (d - 80) * 1.2; mvy = ux * tan * e.spd + uy * (d - 80) * 1.2;
        if (e.cd <= 0) {
          const r2 = Math.random();
          if (r2 < 0.28) { e.st = "tw"; e.t = 0; e.ax = ux; e.ay = uy; tels.push({ x: e.x, y: e.y - 4, r: 0, t: 0, max: ph2 ? 0.5 : 0.65, a: Math.atan2(uy, ux), len: 120 }); tone(320, 0.4, "triangle", 0.03, 400); }
          else if (r2 < 0.55) { e.st = "lw"; e.t = 0; e.ax = ux; e.ay = uy; tels.push({ x: e.x, y: e.y, r: 0, t: 0, max: ph2 ? 0.55 : 0.75, a: Math.atan2(uy, ux), len: 160 }); noise(0.6, 300, 1, 0.06); }
          else if (r2 < 0.8) { e.st = "bw"; e.t = 0; tels.push({ x: e.x, y: e.y, r: 46, t: 0, max: 0.8, a: 0, len: 0 }); tone(200, 0.7, "sawtooth", 0.03, 300); }
          else { const sp = nlFree([4, 8, 23, 15], -1, 100); e.st = "camo"; e.t = 0; corT.set(e, sp || [e.x, e.y]); noise(0.5, 900, 0.6, 0.03); flo(e.x, e.y - 30, "¡Se camufla!", "#c8e8a0"); }
        }
      } else if (e.st === "camo") { const tg = corT.get(e) || [e.x, e.y], qx = tg[0] - e.x, qy = tg[1] - e.y, qd = Math.hypot(qx, qy) || 1; mvx = (qx / qd) * 150; mvy = (qy / qd) * 150; if (qd < 8 || e.t > 1.7) { e.st = "lw"; e.t = 0.2; e.ax = ux; e.ay = uy; tels.push({ x: e.x, y: e.y, r: 0, t: 0, max: 0.55, a: Math.atan2(uy, ux), len: 160 }); noise(0.6, 300, 1, 0.06); } }
      else if (e.st === "tw") { if (e.t > (ph2 ? 0.5 : 0.65)) { e.st = "tongue"; e.t = 0; corL.set(e, 0); tone(500, 0.15, "square", 0.03, -300); } }
      else if (e.st === "tongue") {
        const k = e.t < 0.15 ? e.t / 0.15 : Math.max(0, 1 - (e.t - 0.2) / 0.15); let L = 0; const x0 = e.x + e.ax * 14, y0 = e.y - 10 + e.ay * 6;
        while (L < 120 * k && !solidAt(x0 + e.ax * L, y0 + e.ay * L + 8)) L += 4; corL.set(e, L);
        if (e.hc <= 0) for (let q = 0; q <= L; q += 4) if (Math.hypot(x0 + e.ax * q - P.x, y0 + e.ay * q - (P.y - 8)) < 8) { if (hurtP(16, e.x, e.y)) flo(P.x, P.y - 40, "¡Lengua!", "#ff8ab0"); e.hc = 0.6; break; }
        if (e.t > 0.4) { e.st = "rec"; e.t = 0; corL.set(e, 0); }
      }
      else if (e.st === "lw") { if (e.t > (ph2 ? 0.55 : 0.75)) { e.st = "lunge"; e.t = 0; tone(90, 0.4, "sawtooth", 0.06, -30); } }
      else if (e.st === "lunge") { dmg = 22; mvx = e.ax * 250; mvy = e.ay * 250; if (e.t > 0.5) { e.st = "rec"; e.t = 0; } }
      else if (e.st === "bw") { if (e.t > 0.8) { const n = ph2 ? 12 : 9; for (let i = 0; i < n; i++) { const a = (i * 6.283) / n + e.t; projs.push({ x: e.x, y: e.y - 8, vx: Math.cos(a) * 85, vy: Math.sin(a) * 85, dmg: 12, life: 2.4, foe: true, pierce: 0, hits: [], k: 1 }); } if (ph2 && e.ph === 0) { e.ph = 1; e.t = 0.45; } else { e.ph = 0; e.st = "rec"; e.t = 0; } shake = 4; noise(0.3, 500, 1, 0.05); } }
      else if (e.st === "rec") { if (e.t > 0.6) { e.st = "stalk"; e.cd = ph2 ? rnd(0.9, 1.3) : rnd(1.4, 2); } }
    }
    if (lc.mech === "pantano" && e.k !== "murci" && e.k !== "lazo" && tileAt(e.x, e.y) === 10) { mvx *= 0.75; mvy *= 0.75; }
    if ((has("hoacin") && d < 70) || (pIsl && d < 90)) { mvx *= pIsl ? 0.45 : 0.6; mvy *= pIsl ? 0.45 : 0.6; }
    if (e.k === "murci" || e.k === "lazo") { e.x = clamp(e.x + (mvx + e.kx) * dt, 20, MW * TS - 20); e.y = clamp(e.y + (mvy + e.ky) * dt, 20, MH * TS - 20); }
    else { const bl = moveE(e, (mvx + e.kx) * dt, (mvy + e.ky) * dt, Math.min(6, e.r * 0.7)); if (bl && e.st === "lunge") { e.st = "rec"; e.t = -0.6; e.stun = 1; shake = 6; thud(0.08); flo(e.x, e.y - 24, "¡Aturdido!", "#ffd21a"); breakTree(e); } if (bl && e.st === "c") { e.st = "r"; e.t = 0; } }
    e.kx *= Math.pow(0.002, dt); e.ky *= Math.pow(0.002, dt);
    if (d < e.r + 6 && e.hc <= 0 && e.stun <= 0 && e.k !== "espinero") { if (hurtP(dmg * (reg ? 1.3 : 1), e.x, e.y)) e.hc = 0.9; else e.hc = 0.4; }
  }

  // ---------- escena lateral (Iwia) ----------
  function startSide(): void {
    scene = "side"; sT = 0; reg = 1; racha = 0;
    P.x = 50; P.y = GR; P.vx = 0; P.vy = 0; P.gr = true; P.fx = 1; P.fy = 0; P.ammo = R.ammoMax; P.ab = [0, 0]; P.dash = 0; P.dashCd = 0; P.inv = 0; P.sta = 100; P.orb = 0; P.speedT = 0; P.wpn = 0; P.pal = 0; P.sh3 = has("guacamayo") ? 3 : 0; P.shRg = 0;
    iwPos = iwTgt = IWX; iwN = 0; bar2T = 0;
    iw = { hp: 8000, max: 8000, ph: 1, st: "roar", t: 0, dur: 1.6, atk: "", arm: 0, arm2: 0, lean: 0, mouth: 1, fl: 0, stun: 0, deadT: 0, last: "", inv: 1.6, rage: 0, q: [], trans: 0, hurt: 0 };
    shocks = []; rocks = []; sweeps = []; marks = []; falls = []; asts = []; orbs = []; projs = []; parts = []; flos = [];
    astT = 4; sun = 0; sunT = 0; sunReady = false; astFirst = true;
    sideBg = mk(W, H); const sv = g; void sv;
    shake = 8; thud(0.1); tone(70, 1.1, "sawtooth", 0.07, -30); roar(true);
    sayB("¡Salta las ondas (W/Espacio) y dispara a la cabeza!", "¡Salta las ondas con Salto y dispara con Atacar!", "jmp", 3.5);
  }
  const pS = (): number => (iw.ph === 1 ? 1 : 0.78);
  function sideAim(): number[] {
    if (mUsed > 0) { const ax = mx - P.x, ay = my - (P.y - 16), d = Math.hypot(ax, ay) || 1; return [ax / d, ay / d]; }
    if (touchOn) { // apuntado automático en celular: espíritu cercano o cabeza de Iwia
      let tx3 = iwHX(), ty3 = iwHY(); for (const o of orbs) if (Math.hypot(o.x - P.x, o.y - P.y) < 90) { tx3 = o.x; ty3 = o.y; break; }
      const ax = tx3 - P.x, ay = ty3 - (P.y - 16), d = Math.hypot(ax, ay) || 1; return [ax / d, ay / d];
    }
    return [P.fx >= 0 ? 0.97 : -0.97, -0.24];
  }
  function hitIw(d: number, x: number, y: number, crit: boolean, pl?: boolean): void {
    if (iw.st === "dead" || iw.inv > 0) { tone(180, 0.04, "square", 0.012, 0); return; }
    const c = crit || Math.random() < critCh();
    if (pl) rachaUp();
    const dmg = Math.round(d * R.dmg * (c ? critMul() : 1) * (iw.stun > 0 ? 1.3 : 1));
    iw.hp -= dmg; iw.fl = 0.07; if (iw.ph === 1 && Math.hypot(x - iwHX(), y - iwHY()) < 26) iw.hurt = 0.35; sun = Math.min(100, sun + dmg * 0.13);
    flo(x, y, c ? dmg + "!" : String(dmg), c ? "#ffd21a" : "#f4ead8"); burst(x, y, 4, "#ffd24a", 60);
    tone(rnd(240, 320), 0.05, "square", 0.02, -100);
    if (sun >= 100 && !sunReady) { sunReady = true; sayB("¡El SOPLO DEL SOL está listo! Presiona X", "¡El SOPLO DEL SOL está listo! Toca Soplo del Sol", "x", 3.5); tone(880, 0.3, "triangle", 0.05, 0); }
    if (iw.hp <= 0) { iw.hp = 0; iw.st = "dead"; iw.deadT = 0; shake = 14; burst(iwFoot() - 10, GR - 100, 60, "#1a0f24", 160); tone(70, 1.5, "sawtooth", 0.08, -40); noise(1.2, 200, 0.7, 0.1); return; }
    if (iw.ph === 1 && iw.hp < iw.max * 0.5) {
      iw.hp = iw.max * 0.5; bar2T = 1.2; iwTgt = IWX + 24; iwN = 0;
      iw.ph = 2; iw.trans = 1.15; iw.st = "roar"; iw.t = 0; iw.dur = 1.6; iw.inv = 1.6; shocks = []; sweeps = []; shake = 12; tone(60, 1.2, "sawtooth", 0.08, -20); roar(true);
      R.birds.forEach((s: Sp, i: number) => asts.push({ sp: s, x: -10 - i * 14, y: rnd(20, 80), t: -0.3 * i, heal: s === "eufonia", sy: 0 })); astT = 4;
      openDlg([l("IE", "¡Esas aves eran MÍAS! ¡Las devoraré otra vez!"), l("E", "Nunca fueron tuyas. ¡Aves, conmigo!")], () => { if (amu() && R.dove > 0) sayB("¡Todas tus aves te ayudan! · V: llama a Yápankam", "¡Todas tus aves te ayudan! · toca Paloma: llama a Yápankam", "pal", 3.5); else say("¡Sigue en pie! Cuidado con el barrido, su aliento y los espíritus", 3.2); }, undefined, true);
    }
    if (iw.ph === 2 && !iw.rage && iw.hp < iw.max * 0.25) { iw.rage = 1; iw.st = "roar"; iw.t = 0; iw.dur = 1.4; iw.inv = 1.4; iw.q = ["slam", "throw", "sweep", "orbs"]; shake = 12; tone(55, 1.2, "sawtooth", 0.08, -20); roar(false); say("¡Iwia se enfurece! Ataques en cadena: mira las señales", 3); }
  }
  function pickAtk(): string {
    if (iw.q.length) { const a = iw.q.shift() as string; iw.last = a; return a; }
    const o = iw.ph === 1 ? ["slam", "throw", "slam", "throw"] : ["slam", "throw", "sweep", "debris", "inhale", "orbs", "sweep", "orbs"];
    let a = pick(o); if (a === iw.last) a = o[(o.indexOf(a) + 1) % o.length]; if (!iw.last) a = "slam"; iw.last = a; return a;
  }
  function updSide(dt: number): void {
    R.time += dt;
    const left = kd("KeyA", "ArrowLeft") || (tJ.on && tJ.x < -0.3), right = kd("KeyD", "ArrowRight") || (tJ.on && tJ.x > 0.3);
    P.cd -= dt; P.dashCd -= dt; P.inv -= dt; P.speedT -= dt; P.orb -= dt; P.eatCd -= dt; P.slash -= dt; P.ab[0] -= dt; P.ab[1] -= dt; P.anim += dt; iw.inv -= dt; iw.fl -= dt; P.pal -= dt; shieldRegen(dt);
    P.ammoT += dt; if (P.ammoT > 0.5 * atkM() && P.ammo < R.ammoMax) { P.ammo++; P.ammoT = 0; }
    P.sh = (mR || kd("KeyK")) && P.sta > 4 && P.dash <= 0; if (P.sh && !P.shW) P.shT = 0; P.shW = P.sh; P.shT += dt;
    P.sta = P.sh ? Math.max(0, P.sta - (10 * dt) / R.shield) : Math.min(100, P.sta + 28 * dt);
    if (pr("KeyQ") || wheel !== 0) P.wpn = 1 - P.wpn;
    if (pr("KeyZ")) eat(); if (pr("KeyV")) callDove();
    if (pr("KeyC") && P.ammo < R.ammoMax) { P.ammo = R.ammoMax; P.ammoT = 0; relFlash = 0.28; tone(880, 0.06, "square", 0.025, 200); }
    if (pr("KeyX")) { if (sunReady) { sunReady = false; sun = 0; sunT = 2; sunTick = 0; iw.stun = Math.max(iw.stun, 3); iw.st = "idle"; iw.t = 0; iw.dur = 3; shocks = []; sweeps = []; shake = 10; hurtFl = 0; tone(523, 0.8, "triangle", 0.06, 0); tone(784, 0.8, "triangle", 0.05, 0, 0.15); tone(1046, 1, "triangle", 0.05, 0, 0.3); for (let i = 0; i < Math.min(30, R.revived + 6); i++) flys.push({ k: R.birds.length ? R.birds[i % R.birds.length] : SPL[i % 9], x: rnd(-40, 0), y: rnd(10, 150), vx: rnd(180, 260), vy: rnd(-40, 20), t: 2 }); } else say("El Soplo del Sol se carga al golpear a Iwia", 1.6); }
    if (sunT > 0) { sunT -= dt; sunTick -= dt; if (sunTick <= 0) { sunTick = 0.1; hitIw(9, iwFoot() + rnd(-30, 20), GR - rnd(40, 130), false); } }
    const colP = has("ermitano");
    if (pr("ShiftLeft", "ShiftRight") && colP && P.dashCd <= 0) { P.ddx = left && !right ? -1 : right && !left ? 1 : P.fx >= 0 ? 1 : -1; P.dash = 0.16; P.dashCd = 0.75 * R.dashMul * (colP ? 0.7 : 1); P.inv = Math.max(P.inv, 0.18); noise(0.12, 700, 1.4, 0.04); }
    if (pr("KeyW", "ArrowUp", "Space")) P.jb = 0.12;
    const sp = 92 * spdM() * (P.speedT > 0 ? 1.4 : 1) * (P.sh ? 0.5 : 1);
    if (P.dash > 0) { P.dash -= dt; P.vx = P.ddx * 260; P.vy = 0; parts.push({ x: P.x, y: P.y - 14, vx: 0, vy: 0, life: 0.2, max: 0.2, c: "#c8f0ff", s: 2, gr: 0 }); }
    else { P.vx = left && !right ? -sp : right && !left ? sp : 0; if (P.vx) P.fx = Math.sign(P.vx); footstep(dt, P.vx !== 0 && P.gr); }
    if (mUsed > 0 && P.dash <= 0) P.fx = mx >= P.x ? 1 : -1;
    P.coy = P.gr ? 0.1 : P.coy - dt; P.jb -= dt;
    if (P.jb > 0 && P.coy > 0 && P.dash <= 0) { P.vy = -255; P.gr = false; P.coy = 0; P.jb = 0; tone(420, 0.08, "square", 0.02, -200); }
    if (P.dash <= 0) P.vy += 700 * dt;
    if (iw.st === "atk" && iw.atk === "inhale") { P.x += 62 * dt * (P.sh ? 0.4 : 1); if (Math.random() < 0.5) parts.push({ x: rnd(0, 200), y: rnd(40, 160), vx: 160, vy: (GR - 104 - 100) * 0.3, life: 0.6, max: 0.6, c: pick(["#3a7e3a", "#7a5a36", "#2a5a30"]), s: 2, gr: 0 }); }
    const py0 = P.y; P.x = clamp(P.x + P.vx * dt, 10, iwFoot() - 50); P.y += P.vy * dt; P.gr = false;
    if (P.vy >= 0 && P.y >= GR) { P.y = GR; P.vy = 0; P.gr = true; }
    if (!kd("KeyS", "ArrowDown") && !(tJ.on && tJ.y > 0.75)) for (const p of PLAT) if (P.x + 4 > p.x && P.x - 4 < p.x + p.w && P.vy >= 0 && py0 <= p.y + 2 && P.y >= p.y) { P.y = p.y; P.vy = 0; P.gr = true; }
    if ((mL || kd("KeyJ")) && P.cd <= 0 && !P.sh) attack(true);
    // dardos vs Iwia
    for (const p of projs) {
      p.x += p.vx * dt; p.y += p.vy * dt; p.life -= dt; if (p.life <= 0 || p.foe) continue;
      const head = Math.hypot(p.x - iwHX(), p.y - iwHY()) < 24, body = ((p.x - iwBX()) / iwBRX()) ** 2 + ((p.y - iwBY()) / iwBRY()) ** 2 < 1;
      if (head || body) { p.life = 0; if (head) { hitIw(p.dmg * 1.5, p.x, p.y, false, true); if (Math.random() < 0.3) flo(p.x, p.y - 8, "¡Cabeza!", "#ffd21a"); } else hitIw(p.dmg, p.x, p.y, false, true); }
      for (const r of rocks) if (Math.hypot(r.x - p.x, r.y - p.y) < r.r + 2) { p.life = 0; }
      for (const o of orbs) if (p.life > 0 && o.hp > 0 && Math.hypot(o.x - p.x, o.y - p.y) < 8) { p.life = 0; o.hp--; burst(o.x, o.y, 5, "#b48cff", 50); if (o.hp <= 0) { sun = Math.min(100, sun + 3); tone(700, 0.08, "triangle", 0.03, 200); } }
    }
    projs = projs.filter((p: Proj) => p.life > 0 && p.x > -10 && p.x < W + 10 && p.y > -20 && p.y < H);
    // IA de Iwia
    if (bar2T > 0) bar2T = Math.max(0, bar2T - dt);
    if (iw.st !== "dead" && Math.abs(iwTgt - iwPos) > 0.5) { const dv = Math.sign(iwTgt - iwPos) * Math.min(Math.abs(iwTgt - iwPos), 46 * dt); iwPos += dv; if (Math.floor(sT * 3) !== Math.floor((sT - dt) * 3)) { thud(0.04); burst(iwPos - 20, GR - 2, 4, "#6a4a28", 40, 20); } if (P.x > iwPos - 80) P.x = iwPos - 80; }
    if (iw.trans > 0) iw.trans = Math.max(0, iw.trans - dt);
    if (iw.hurt > 0) iw.hurt = Math.max(0, iw.hurt - dt);
    if (iw.st !== "dead") {
      iw.t += dt; const u = iw.dur > 0 ? clamp(iw.t / iw.dur, 0, 1) : 1;
      if (iw.stun > 0) { iw.stun -= dt; iw.arm = 0.5; iw.lean = 4; iw.mouth = 0.2; }
      else if (iw.st === "roar") { iw.mouth = 1; iw.arm = -0.3 + Math.sin(iw.t * 10) * 0.2; iw.lean = Math.sin(iw.t * 8) * 3; if (iw.t >= iw.dur) { iw.st = "idle"; iw.t = 0; iw.dur = 0.6; } }
      else if (iw.st === "idle") { iw.arm *= 0.9; iw.arm2 *= 0.9; iw.mouth = 0.15; iw.lean = Math.sin(sT * 1.2) * 2; if (iw.t >= iw.dur) { iw.atk = pickAtk(); iw.st = "wind"; if (iw.atk === "slam" || iw.atk === "sweep") growl(); else if (iw.atk === "inhale") roar(false); iw.t = 0; iw.dur = { slam: 0.85, throw: 0.7, sweep: 0.9, debris: 0.8, inhale: 0.6, orbs: 0.9 }[iw.atk] as number * pS(); if (iw.atk === "debris") { for (let i = 0; i < 4 + iw.ph; i++) marks.push({ x: rnd(14, iwFoot() - 30), y: GR, t: 0, max: iw.dur }); const p = pick(PLAT); marks.push({ x: p.x + rnd(8, p.w - 8), y: p.y, t: 0, max: iw.dur }); } if (iw.atk === "slam") noise(0.4, 80, 0.8, 0.04); if (iw.atk === "inhale") say("¡Te jala! Corre a la izquierda o usa el Tantar", 2); } }
      else if (iw.st === "wind") {
        if (iw.atk === "slam") { iw.arm = -1.6 * u; iw.lean = 6 * u; } else if (iw.atk === "throw") { iw.arm2 = -1.4 * u; } else if (iw.atk === "sweep") { iw.arm = 0.8 * u; iw.lean = -4 * u; } else if (iw.atk === "inhale") { iw.mouth = u; iw.lean = -3 * u; } else { iw.arm = -1 * u; iw.arm2 = -1 * u; }
        if (iw.t >= iw.dur) fireIw();
      } else if (iw.st === "atk") {
        if (iw.atk === "slam") { iw.arm = 0.6; iw.lean = -5; } else if (iw.atk === "sweep") iw.arm = 1.5; else if (iw.atk === "inhale") iw.mouth = 1;
        if (iw.t >= iw.dur) { iw.st = "idle"; iw.t = 0; iw.dur = iw.q.length ? 0.45 : iw.ph === 1 ? 1.15 : iw.rage ? 0.65 : 0.8; iw.atk = ""; if (!iw.q.length && ++iwN >= (iw.ph === 1 ? 4 : 3)) { iwN = 0; iwTgt = iwTgt > IWX + 8 ? IWX : IWX + 24; iw.dur += 0.7; flo(iwPos - 20, GR - 150, iwTgt > iwPos ? "Iwia retrocede" : "¡Iwia avanza!", "#ff8a6a"); } }
      }
      if (iw.st === "atk" && iw.atk === "inhale" && P.x > iwFoot() - 80 && P.inv <= 0) { if (sHurt(18)) P.x -= 40; }
    } else { iw.deadT += dt; iw.lean = iw.deadT * 10; if (iw.deadT > 3) goStage(stageI + 1); }
    // peligros
    for (const s of shocks) { s.x += s.vx * dt; if (Math.abs(s.x - P.x) < 9 && P.y > GR - 12) sHurt(16); }
    shocks = shocks.filter((s: { x: number }) => s.x > -20);
    for (const r of rocks) { r.x += r.vx * dt; r.y += r.vy * dt; r.vy += 500 * dt; if (Math.hypot(r.x - P.x, r.y - (P.y - 14)) < r.r + 6) { if (P.sh && Math.sign(r.x - P.x) === Math.sign(P.fx || 1)) { r.y = 999; tone(500, 0.06, "square", 0.03, -200); burst(P.x + P.fx * 8, P.y - 14, 6, "#d8b070", 60); } else if (sHurt(16)) r.y = 999; } if (P.orb > 0 && Math.hypot(r.x - P.x, r.y - (P.y - 14)) < 22) { r.y = 999; burst(r.x, r.y, 6, "#ffd21a", 60); } if (r.y > GR - 2 && r.y < 900) { burst(r.x, GR, 6, "#6a4a28", 60, 60); r.y = 999; } }
    rocks = rocks.filter((r: Rock) => r.y < 900);
    for (const s of sweeps) { s.x += s.vx * dt; s.life -= dt; if (P.x > s.x - 6 && P.x < s.x + 40 && P.y > GR - 36) sHurt(20); }
    sweeps = sweeps.filter((s: { life: number }) => s.life > 0);
    for (const m of marks) m.t += dt;
    if (iw.st === "atk" && iw.atk === "debris" && marks.length) { for (const m of marks) falls.push({ x: m.x, y: -10, vy: 160 }); marks = []; }
    for (const f of falls) { f.vy += 300 * dt; f.y += f.vy * dt; if (Math.hypot(f.x - P.x, f.y - (P.y - 14)) < 10) { if (P.sh && P.y - 14 > f.y) { f.y = 999; } else if (sHurt(14)) f.y = 999; } for (const p of PLAT) if (f.y >= p.y && f.y < p.y + 8 && f.x > p.x && f.x < p.x + p.w) { burst(f.x, p.y, 5, "#4a3a28", 50, 40); f.y = 999; } if (f.y > GR && f.y < 900) { burst(f.x, GR, 5, "#4a3a28", 50, 40); f.y = 999; } }
    falls = falls.filter((f: { y: number }) => f.y < 900);
    // espíritus de sombra (fase 2): persiguen lento; 2 dardos los deshacen; el Tantar los bloquea
    for (const o of orbs) { o.t += dt; const ax = P.x - o.x, ay = P.y - 16 - o.y, dd = Math.hypot(ax, ay) || 1; o.vx += (ax / dd) * 70 * dt; o.vy += (ay / dd) * 70 * dt; const v = Math.hypot(o.vx, o.vy), vm = has("hoacin") ? 46 : 58; if (v > vm) { o.vx *= vm / v; o.vy *= vm / v; } o.x += o.vx * dt; o.y += o.vy * dt; if (dd < 10 && o.hp > 0) { o.hp = 0; if (P.sh) { burst(o.x, o.y, 8, "#b48cff", 60); tone(500, 0.06, "square", 0.03, -200); } else sHurt(12); } }
    orbs = orbs.filter((o: { hp: number; t: number }) => o.hp > 0 && o.t < 7);
    if (P.x > iwFoot() - 76 && P.y > GR - 100 && iw.st !== "dead" && Math.abs(iwTgt - iwPos) < 0.5) { if (sHurt(14)) { P.x -= 24; P.vx = -100; } }
    // apoyo automático de las aves revividas
    astT -= dt;
    if (astT <= 0 && iw.st !== "dead") {
      // fase 1: solo actúan el halcón (ataca) y la eufonia (cura); fase 2: todas las aves rescatadas
      astT = iw.ph === 1 ? 5 : 3.2;
      const hb = has("eufonia") && R.hp < R.maxHp * 0.55, atk: Sp[] = iw.ph === 1 ? R.birds.filter((s: Sp) => s === "halcon") : R.birds.filter((s: Sp) => s !== "eufonia");
      if (hb || atk.length) { const sp2: Sp = hb ? "eufonia" : pick(atk); asts.push({ sp: sp2, x: -10, y: rnd(20, 70), t: 0, heal: hb, sy: 0 }); if (astFirst) { astFirst = false; say(iw.ph === 1 ? "¡Tus aves pelean contigo!" : "¡Todas tus aves vienen a ayudarte!", 2.5); } }
    }
    for (const a of asts) { const t0 = a.t; a.t += dt; const tx2 = a.heal ? P.x : iwHX(), ty2 = a.heal ? P.y - 30 : iwHY(); a.x += (tx2 - a.x) * Math.min(1, dt * 4); a.y += (ty2 - a.y) * Math.min(1, dt * 4); if (t0 < 0.8 && a.t >= 0.8) { chirp(a.sp); if (a.heal) heal(14); else { hitIw(((a.sp === "halcon" ? 1.6 : 1) * R.birdDmg * (6 + Math.min(20, R.revived * 0.6))) / R.dmg, a.x, a.y, false); sun = Math.min(100, sun + 6); } } }
    asts = asts.filter((a: Ast) => a.t < 1.4);
    for (const f of flys) { f.t -= dt; f.x += f.vx * dt; f.y += f.vy * dt; if (scene === "side") f.vy += ((GR - 100) - f.y) * dt * 2; }
    flys = flys.filter((f: Fly) => f.t > 0);
  }
  function fireIw(): void {
    iw.st = "atk"; iw.t = 0;
    if (iw.atk === "slam") { iw.dur = 0.25; shake = 10; thud(0.1); burst(iwFoot() - 50, GR - 4, 16, "#6a4a28", 90, 60); shocks.push({ x: iwFoot() - 50, vx: -(150 + iw.ph * 25) }); if (iw.ph === 2) shocks.push({ x: iwFoot() - 50, vx: -95 }); }
    else if (iw.atk === "throw") { iw.dur = 0.25; noise(0.2, 400, 1.2, 0.05); for (let i = 0; i < iw.ph; i++) { const ox = iwFoot() + 16, oy = GR - 130, tx2 = clamp(P.x + rnd(-14, 14), 12, iwFoot() - 30), T = 0.9 + i * 0.18, gy = 500; rocks.push({ x: ox, y: oy, vx: (tx2 - ox) / T, vy: (P.y - 12 - oy) / T - 0.5 * gy * T, r: 6 }); marks.push({ x: tx2, y: P.gr ? P.y : GR, t: 0, max: -T }); } }
    else if (iw.atk === "sweep") { iw.dur = 0.55 * pS(); noise(0.35, 220, 0.7, 0.07); sweeps.push({ x: iwFoot() - 20, vx: -440, life: 0.6 }); }
    else if (iw.atk === "inhale") { iw.dur = 2.2; noise(2.2, 300, 0.5, 0.06); }
    else if (iw.atk === "orbs") { iw.dur = 0.4; tone(200, 0.5, "triangle", 0.05, -120); const n = iw.rage ? 4 : 3; for (let i = 0; i < n; i++) orbs.push({ x: iwFoot() - 10, y: GR - 124 + i * 16, vx: -30 - i * 8, vy: rnd(-20, 20), hp: 2, t: 0 }); }
    else { iw.dur = 0.3; noise(0.3, 300, 1, 0.06); }
  }
  function sHurt(d: number): boolean {
    if (P.inv > 0 || P.dash > 0 || iw.st === "dead") return false;
    if (shieldHit(P.x, P.y - 16)) return false;
    d = Math.round(d * (has("mirlo") ? 0.75 : 1)); R.hp -= d; rachaReset(); P.inv = 0.9; shake = Math.max(shake, 6); hurtFl = 0.3; stop = Math.max(stop, 0.06);
    flo(P.x, P.y - 34, "-" + d, "#ff5a4a"); tone(150, 0.2, "sawtooth", 0.06, -70); burst(P.x, P.y - 14, 10, "#ff6a4a", 80, 40);
    if (R.hp <= 0) { R.hp = 0; ov = "dead"; sT = 0; tone(80, 0.8, "sawtooth", 0.07, -40); }
    return true;
  }

  // ---------- dibujo de escenarios ----------
  function jea(x: number, y: number, ruin: boolean, fire: boolean, t: number): void {
    rect(x - 22, y - 14, 44, 14, ruin ? "#3a281a" : "#6a4424"); for (let i = -20; i < 22; i += 4) rect(x + i, y - 14, 1, 14, ruin ? "#24180e" : "#4a2e18");
    rect(x - 4, y - 10, 8, 10, "#120a06");
    g.fillStyle = ruin ? "#4a3a20" : "#8a6a34"; ell(x, y - 18, 28, 11); g.fillStyle = ruin ? "#3a2c18" : "#a8844a"; ell(x, y - 21, 22, 7);
    for (let i = -24; i < 24; i += 3) rect(x + i, y - 12 + ((i / 3) % 2 ? 1 : 0), 2, 1, (i / 3) % 2 ? "#ffd21a" : "#b5201c");
    if (ruin) { g.fillStyle = "#0a0a12"; tri(x + 4, y - 29, x + 18, y - 26, x + 10, y - 14); }
    if (fire) for (let i = 0; i < 5; i++) { const fx = x - 18 + i * 9, h = 8 + Math.sin(t * 9 + i * 2) * 4 + (i % 2) * 4; g.fillStyle = "#ff6a1a"; tri(fx - 4, y - 18, fx + 4, y - 18, fx + Math.sin(t * 6 + i) * 2, y - 18 - h); g.fillStyle = "#ffd21a"; tri(fx - 2, y - 18, fx + 2, y - 18, fx, y - 18 - h * 0.55); }
  }
  function sceneryTrees(layer: "all" | "back" | "front"): void {
    seed = 9;
    for (let i = 0; i < 9; i++) {
      const x = sra(0, 320), h = sra(60, 110);
      const iwFg = i === 8;
      if (layer === "back" && iwFg) continue;
      if (layer === "front" && !iwFg) continue;
      rect(x, 140 - h, 5, h, "#2a1a10");
      g.fillStyle = i % 2 ? "#1a4a24" : "#163e20";
      ell(x + 2, 140 - h, 22, 13);
      g.fillStyle = "#2a6a30";
      ell(x - 4, 136 - h, 9, 4);
    }
  }
  function sceneryFx(o: Scn, t: number, wash: boolean): void {
    if (o.fire) {
      if (wash) { g.fillStyle = "rgba(255,90,20,0.16)"; g.fillRect(0, 0, W, H); }
      for (let i = 0; i < 40; i++) { const ex = (i * 47 + t * 8 + Math.sin(t + i) * 10) % 320, ey = 180 - ((t * 30 + i * 23) % 180); rect(ex, ey, 1, 1, i % 3 ? "#ff8a2a" : "#ffd21a"); }
      for (let i = 0; i < 10; i++) featherIco((i * 37 + t * 6) % 320, (t * 14 + i * 29) % 180, SPL[i % 6], t + i);
    }
    if (o.sat < 1) { g.save(); g.globalCompositeOperation = "saturation"; g.globalAlpha = 1 - o.sat; g.fillStyle = "#808080"; g.fillRect(0, 0, W, H); g.restore(); }
    if (o.dark > 0) { g.fillStyle = `rgba(2,4,8,${o.dark})`; g.fillRect(0, 0, W, H); }
  }
  function scenery(o: Scn, t: number, layer: "all" | "back" | "front" = "all"): void {
    if (layer === "front") { sceneryTrees("front"); return; }
    const skies = [["#07070f", "#3a0e10"], ["#24304a", "#e8945a"], ["#5aa8c8", "#d8ecc0"], ["#0e0e16", "#3a2838"]];
    const sk = g.createLinearGradient(0, 0, 0, 140); sk.addColorStop(0, skies[o.sky][0]); sk.addColorStop(1, skies[o.sky][1]); g.fillStyle = sk; g.fillRect(0, 0, W, H);
    if (o.sky === 1 || o.sky === 2) { g.fillStyle = o.sky === 1 ? "#ffd27a" : "#fff6c8"; ell(250, o.sky === 1 ? 104 : 30, 13, 13); }
    if (o.sky === 0 && !o.fire) { g.fillStyle = "#d8d8c8"; ell(60, 30, 8, 8); }
    seed = 5; for (let i = 0; i < 14; i++) { const x = sra(-20, 340), r = sra(20, 40); g.fillStyle = i % 2 ? "#0f2a1a" : "#14341e"; ell(x, 122, r, r * 0.8); }
    sceneryTrees(layer === "back" ? "back" : "all");
    rect(0, 140, W, 40, "#24502a"); seed = 13; for (let i = 0; i < 60; i++) rect(sra(0, 320), sra(140, 178), 2, 2, i % 2 ? "#2e6232" : "#1c4222");
    rect(0, 150, W, 6, "#5a4026");
    for (let i = 0; i < o.huts; i++) jea(46 + i * 96, 152, o.ruin, o.fire, t);
    if (o.birds && o.huts && !o.fire) for (let i = 0; i < o.huts; i++) { g.fillStyle = "rgba(220,220,220,0.25)"; ell(46 + i * 96 + 6 + Math.sin(t + i) * 3, 120 - ((t * 8 + i * 9) % 30), 3, 2); }
    for (let i = 0; i < o.birds; i++) { const k = SPL[i % 6], x = ((i * 53 + t * (22 + (i % 5) * 6)) % 360) - 20, y = 16 + ((i * 37) % 80) + Math.sin(t * 2 + i) * 4; bird(x, y, k, t * 14 + i, false, 1); }
    if (layer === "all") sceneryFx(o, t, true);
    else if (o.fire) { g.fillStyle = "rgba(255,90,20,0.16)"; g.fillRect(0, 0, W, H); }
  }
  function jeaIn(t: number): void {
    rect(0, 0, W, H, "#4a3018"); for (let x = 0; x < W; x += 7) rect(x, 0, 1, 150, "#3a2410");
    rect(0, 126, W, 54, "#2e2014"); rect(0, 126, W, 2, "#1a120a");
    const dg = g.createLinearGradient(0, 60, 0, 126); dg.addColorStop(0, "#e8945a"); dg.addColorStop(1, "#ffd27a"); g.fillStyle = dg; g.fillRect(226, 60, 56, 66);
    g.fillStyle = "rgba(255,210,140,0.12)"; tri(226, 126, 282, 126, 200, 180);
    rect(30, 116, 70, 8, "#a08050"); for (let i = 32; i < 98; i += 4) rect(i, 117, 2, 6, "#806030");
    rect(140, 40, 50, 2, "#5a3a1e"); rect(186, 39, 4, 4, "#c9b48c");
    g.fillStyle = "#5a3418"; ell(60, 70, 10, 16); for (let i = 0; i < 5; i++) rect(54, 60 + i * 5, 12, 1, i % 2 ? "#b5201c" : "#111");
    for (let i = 0; i < 4; i++) { const a = Math.sin(t * 2 + i) * 0.5 + 0.5; g.fillStyle = `rgba(255,230,180,${0.15 + a * 0.15})`; g.fillRect(230 + i * 12, 70 + ((t * 10 + i * 20) % 70), 1, 1); }
  }
  type IWStore = { v: Uint8Array | null; cvs: HTMLCanvasElement | null; ctx: CanvasRenderingContext2D | null; key: string };
  const mkStore = (): IWStore => ({ v: null, cvs: null, ctx: null, key: "" });
  const iw1Stores: IWStore[] = [mkStore(), mkStore(), mkStore(), mkStore(), mkStore()];
  const iw2Store: IWStore = mkStore();
  // ---------- Iwia v16 (secciones 1 a 4.1): sprite de pixel art 46x53 dibujado por codigo (sin assets) ----------
  // quieto 2 cuadros, caminar 4. Filas separadas por "|". Blit nativo 1 px (sin escalar ni suavizar).
  const IW16_ST = ["c1", "tut", "c3", "b1"];
  const IW16_PAL: Record<string, string> = {"d":"#0e0a08","s":"#22140d","k":"#422819","m":"#6e482a","l":"#98683e","q":"#343e22","g":"#546234","G":"#7a8646","e":"#f0e6d6","a":"#ffbe1e","A":"#fff096"};
  const IW16_DAT: Record<string, string[]> = {
    idle: ["..............................................|..............................................|.................d.d......d.d.................|................dldld.dd.dldld................|...............dldldldlldldldld...............|................dlmlmlmmlmlmld................|...............dlmmmmmmmmmmmmld...............|..............dlmmmmkkkkkkmmmmld..............|..............dlmmmmmmmmmmmmmmkd..............|..............dlmmmmmmllmmmmmmkd..............|..............dlddddddmlddddddkd..............|..............dldaAdddmmdddAadkd..............|..............dldddAadmmdaAdddkd..............|.........d....dlddddddmmddddddkd....d.........|........dGd...dlmkmmmmmmmmmmkmkd...dGd........|........dmd...dlmkmmmmmmmmmmkmkd...dmd........|.......dGkmd..dlmddddddddddddmkd..dmkGd.......|........ddmd..dlmdedededededdmkd..dmdd........|......dd..dmd..dlddedededededkd..dmd..dd......|.....dGmdddmd..dlddddddddddddkd..dmdddmGd.....|......ddmmmkmd..dlmmmkmmkmmmkd..dmkmmmdd......|........dddddmd.ddmmmmkkmmmmdd.dmddddd........|............dmddlkddmmmmmmddlkddmd............|.............dmgGmmkddksddlmmGgmd.............|............dlgmmmllmkkslmllmmkgd.............|...........dlmlqmkkkkkkskkkkkkqmld............|..........dlmmmkllmmmmksmmmmllkmmld...........|........ddlmmmmkkkkkkkkskkkkkkkmmmldd.........|.......dllmmmmmklmmmmmksmmmmklmmmmmlld........|......dlmmmmmmklkkkkkkkskkkkkklmmmmmmld.......|.....dlmmmmmkdddlmmmmmksmmmmmkddlmmmmmld......|....dldlllmkd..dlmkkkkkskkkkmkd.dlmmlldld.....|....dlllllld....dlmmmmksmmmmkd...dlllllkd.....|....dlmmmmkd....dlmkkslkmkksld...dlmmmmkd.....|...dlmmmmkd.....dmkkkskkskkksd....dlmmmmld....|...dlmmmGgd....dmkslskkkkslmksd...dlgGmmkd....|...dlmmgmkd....dmslskksskkslmsd...dlmmgmkd....|...dlmmqmkd...dmdlkmsdmsdmslldmd..dlmmqmkd....|..dlmmmmkd...dmddgGsldmsdlmGgddmd..dgmmmmld...|..dlmmmmmld...d.dqmlkdmsdllmqd.d...dlmmmmkd...|...dlmmmmkd.....dmgmkdmsdlmgmd.....dlmmmmkd...|...dlmmmmkd...ddllmmkddddlmmlldd...dlmmmmkd...|...dlmmmmkd..dllmmmmkd..dlmmmmlld..dlmmmmkd...|...dldldld...dlllmmkd....dlmmllkd...dldldld...|..dlddlddld..dlklllld....dlllllkd..dlddlddld..|.dld.dld.dld..ddlmmkd....dlmmkdd..dld.dld.dld.|dld..dld..dld..dlmmkd....dlmmkd..dld..dld..dld|dld...dld.dld..dlmmkd....dlmmkd..dld.dld...dld|.d.....d...d.ddlmmmkd....dlmmmldd.d...d.....d.|...........ddllmmmmkd....dlmmmmlldd...........|.........ddllmmmmmmmld..dlmmmmmmmlldd.........|........dllmkdlkdlmmmlddlmmmkdlkdlmlld........|.........dddd.dd.ddddd..ddddd.dd.dddd.........","..............................................|..............................................|..............................................|.................d.d......d.d.................|................dldld.dd.dldld................|...............dldldldlldldldld...............|................dlmlmlmmlmlmld................|...............dlmmmmmmmmmmmmld...............|..............dlmmmmkkkkkkmmmmld..............|..............dlmmmmmmmmmmmmmmkd..............|..............dlmmmmmmllmmmmmmkd..............|..............dlddddddmlddddddkd..............|..............dldaAdddmmdddAadkd..............|..............dldddAadmmdaAdddkd..............|........d.....dlddddddmmddddddkd...d..........|.......dmd....dlmkmmmmmmmmmmkmkd..dmd.........|.......dmd....dlmkmmmmmmmmmmkmkd..dmd.........|......dmGmd...dlmddddddddddddmkd.dmkmd........|.......ddmd...dlmdedededededdmkd.dmdd.........|.....dd..dmd...dlddedededededkd..dmd.dd.......|....dmGddddmd..dlddddddddddddkd.dmdddmmd......|.....ddmmmmkmd..dlmmmkmmkmmmkd..dmmmmdd.......|.......ddddddmd.ddmmmmkkmmmmdd.dmdddd.........|............dmddlkddmmmmmmddlkddmd............|.............dmgGmmkddksddlmmGgmd.............|............dlgmmmllmkkslmllmmkgd.............|...........dlmlqmkkkkkkskkkkkkqmld............|..........dlmmmkllmmmmksmmmmllkmmld...........|........ddlmmmmkkkkkkkkskkkkkkkmmmldd.........|.......dllmmmmmklmmmmmksmmmmklmmmmmlld........|......dlmmmmmmklkkkkkkkskkkkkklmmmmmmld.......|.....dlmmmmmkdddlmmmmmksmmmmmkddlmmmmmld......|....dldlllmkd..dlmkkkkkskkkkmkd.dlmmlldld.....|....dlllllld....dlmmmmksmmmmkd...dlllllkd.....|....dlmmmmkd....dlmkkslkmkksld...dlmmmmkd.....|...dlmmmmkd.....dmkkkskkskkksd....dlmmmmld....|...dlmmmGgd....dmkslskkkkslmksd...dlgGmmkd....|...dlmmgmkd....dmskskksskkslmsd...dlmmgmkd....|...dlmmqmkd...dmdgdmsdmsdmsdgdmd..dlmmqmkd....|..dlmmmmkd...dmddqGskdmsdlmGqddmd..dgmmmmld...|..dlmmmmmld...d.ddmmkdmsdlmmdd.d...dlmmmmkd...|...dlmmmmkd...ddlmmmkdmsdlmmmldd...dlmmmmkd...|...dlmmmmkd..dllmmmmkddddlmmmmlld..dlmmmmkd...|...dlmmmmkd..dlllmmkd....dlmmllkd..dlmmmmkd...|...dldldld...dlklllld....dlllllkd...dldldld...|..dlddlddld...ddlmmkd....dlmmkdd...dlddlddld..|.dld.dld.dld...dlmmkd....dlmmkd...dld.dld.dld.|dld..dld..dld..dlmmkd....dlmmkd..dld..dld..dld|dld...dld.dldddlmmmkd....dlmmmldddld.dld...dld|.d.....d...ddllmmmmkd....dlmmmmlldd...d.....d.|.........ddllmmmmmmmld..dlmmmmmmmlldd.........|........dllmkdlkdlmmmlddlmmmkdlkdlmlld........|.........dddd.dd.ddddd..ddddd.dd.dddd........."],
    walk: ["..............................................|..............................................|.................d.d......d.d.................|................dldld.dd.dldld................|...............dldldldlldldldld...............|................dlmlmlmmlmlmld................|...............dlmmmmmmmmmmmmld...............|..............dlmmmmkkkkkkmmmmld..............|..............dlmmmmmmmmmmmmmmkd..............|..............dlmmmmmmllmmmmmmkd..............|..............dlddddddmlddddddkd..............|..............dldaAdddmmdddAadkd..............|..............dldddAadmmdaAdddkd..............|.........d....dlddddddmmddddddkd....d.........|........dGd...dlmkmmmmmmmmmmkmkd...dGd........|........dmd...dlmkmmmmmmmmmmkmkd...dmd........|.......dGkmd..dlmddddddddddddmkd..dmkGd.......|........ddmd..dlmdedededededdmkd..dmdd........|......dd..dmd..dlddedededededkd..dmd..dd......|.....dGmdddmd..dlddddddddddddkd..dmdddmGd.....|......ddmmmkmd..dlmmmkmmkmmmkd..dmkmmmdd......|........dddddmd.ddmmmmkkmmmmdd.dmddddd........|............dmddlkddmmmmmmddlkddmd............|.............dmgGmmkddksddlmmGgmd.............|.............dgmmmllmkkslmllmmqmld............|............dldqmkkkkkkskkkkklkmmld...........|...........dlmldllmmmmksmmmmkkkmmmldd.........|..........dlmmmkdkkkkkkskkkkdlmmmmmlld........|........ddlmmmmkkmmmmmksmmmmkdlmmmmmmld.......|.......dllmmmmmkkkkkkkkskkkkkkddlmmmmmld......|......dlmmmmmmkdlmmmmmksmmmmmkd.dlmmlldld.....|.....dlmmmmmkdddlmkkkkkskkkkmkd..dlllllkd.....|....dldlllmkd...dlmmmmksmmmmkd...dlmmmmkd.....|....dlllllld....dlmkkslkmkksld....dlmmmmld....|....dlmmmmkd....dmkkkskkskkksd....dlgGmmkd....|...dlmmmmkd....dmkslskkkkslmksd...dlmmgmkd....|...dlmmmGgd....dmskskksskkslmsd...dlmmqmkd....|...dlmmgmkd...dmdgdmsdmsdmslldmd...dgmmmmld...|...dlmmqmkd..dmddqGskdmsdlmGgddmd..dlmmmmkd...|..dlmmmmkd....d.ddmmkdmsdllmqd.d...dlmmmmkd...|..dlmmmmmld...ddlmmmkdmsdlmgmd.....dlmmmmkd...|...dlmmmmkd..dllmmmmkddddlmmlldd...dlmmmmkd...|...dlmmmmkd..dlllmmkkd..dlmmmmlld...dldldld...|...dlmmmmkd..dlkdlmmkd...dlmmllkd..dlddlddld..|...dldldld....dddlmmkd...dlllllkd.dld.dld.dld.|..dlddlddld...ddlmmmkd...dlmmkdd.dld..dld..dld|.dld.dld.dldddllmmmmkd...dlmmkd..dld.dld...dld|dld..dld..dlllmmmmmmmld..dlmmkd...d...d.....d.|dld...dlddllmkdlkdlmmmld.dlmmmldd.............|.d.....d..dddd.dd.ddddd..dlmmmmlldd...........|........................dlmmmmmmmlldd.........|.......................dlmmmkdlkdlmlld........|........................ddddd.dd.dddd.........","..............................................|..............................................|..............................................|.................d.d......d.d.................|................dldld.dd.dldld................|...............dldldldlldldldld...............|................dlmlmlmmlmlmld................|...............dlmmmmmmmmmmmmld...............|..............dlmmmmkkkkkkmmmmld..............|..............dlmmmmmmmmmmmmmmkd..............|..............dlmmmmmmllmmmmmmkd..............|..............dlddddddmlddddddkd..............|..............dldaAdddmmdddAadkd..............|..............dldddAadmmdaAdddkd..............|.........d....dlddddddmmddddddkd....d.........|........dGd...dlmkmmmmmmmmmmkmkd...dGd........|........dmd...dlmkmmmmmmmmmmkmkd...dmd........|.......dGkmd..dlmddddddddddddmkd..dmkGd.......|........ddmd..dlmdedededededdmkd..dmdd........|......dd..dmd..dlddedededededkd..dmd..dd......|.....dGmdddmd..dlddddddddddddkd..dmdddmGd.....|......ddmmmkmd..dlmmmkmmkmmmkd..dmkmmmdd......|........dddddmd.ddmmmmkkmmmmdd.dmddddd........|............dmddlkddmmmmmmddlkddmd............|.............dmgGmmkddksddlmmGgmd.............|............dlgmmmllmkkslmllmmkgd.............|...........dlmlqmkkkkkkskkkkkkqmld............|..........dlmmmkllmmmmksmmmmllkmmld...........|........ddlmmmmkkkkkkkkskkkkkkkmmmldd.........|.......dllmmmmmklmmmmmksmmmmklmmmmmlld........|......dlmmmmmmklkkkkkkkskkkkkklmmmmmmld.......|.....dlmmmmmkdddlmmmmmksmmmmmkddlmmmmmld......|....dldlllmkd..dlmkkkkkskkkkmkd.dlmmlldld.....|....dlllllld....dlmmmmksmmmmkd...dlllllkd.....|....dlmmmmkd....dlmkkslkmkksld...dlmmmmkd.....|...dlmmmmkd.....dmkkkskkskkksd....dlmmmmld....|...dlmmmGgd....dmkslskkkkslmksd...dlgGmmkd....|...dlmmgmkd....dmskskksskkslmsd...dlmmgmkd....|...dlmmqmkd...dmdgdmsdmsdmsdgdmd..dlmmqmkd....|..dlmmmmkd...dmddqGskdmsdlmGqddmd..dgmmmmld...|..dlmmmmmld...d.ddmmkdmsdlmmdd.d...dlmmmmkd...|...dlmmmmkd...ddlmmmkdmsdlmmmldd...dlmmmmkd...|...dlmmmmkd..dllmmmmkddddlmmmmlld..dlmmmmkd...|...dlmmmmkd..dlllmmkd....dlmmllkd..dlmmmmkd...|...dldldld...dlklllld....dlllllkd...dldldld...|..dlddlddld...ddlmmkd....dlmmkdd...dlddlddld..|.dld.dld.dld...dlmmkd....dlmmkd...dld.dld.dld.|dld..dld..dld..dlmmkd....dlmmkd..dld..dld..dld|dld...dld.dldddlmmmkd....dlmmmldddld.dld...dld|.d.....d...ddllmmmmkd....dlmmmmlldd...d.....d.|.........ddllmmmmmmmld..dlmmmmmmmlldd.........|........dllmkdlkdlmmmlddlmmmkdlkdlmlld........|.........dddd.dd.ddddd..ddddd.dd.dddd.........","..............................................|..............................................|.................d.d......d.d.................|................dldld.dd.dldld................|...............dldldldlldldldld...............|................dlmlmlmmlmlmld................|...............dlmmmmmmmmmmmmld...............|..............dlmmmmkkkkkkmmmmld..............|..............dlmmmmmmmmmmmmmmkd..............|..............dlmmmmmmllmmmmmmkd..............|..............dlddddddmlddddddkd..............|..............dldaAdddmmdddAadkd..............|..............dldddAadmmdaAdddkd..............|.........d....dlddddddmmddddddkd....d.........|........dGd...dlmkmmmmmmmmmmkmkd...dGd........|........dmd...dlmkmmmmmmmmmmkmkd...dmd........|.......dGkmd..dlmddddddddddddmkd..dmkGd.......|........ddmd..dlmdedededededdmkd..dmdd........|......dd..dmd..dlddedededededkd..dmd..dd......|.....dGmdddmd..dlddddddddddddkd..dmdddmGd.....|......ddmmmkmd..dlmmmkmmkmmmkd..dmkmmmdd......|........dddddmd.ddmmmmkkmmmmdd.dmddddd........|............dmddlkddmmmmmmddlkddmd............|............dlmgGmmkddksddlmmGgmd.............|...........dlmlmmmllmkkslmllmmkd..............|..........dlmmmkmkkkkkkskkkkkkdgd.............|........ddlmmmmkklmmmmksmmmmldqmld............|.......dllmmmmmkdkkkkkkskkkkdlkmmld...........|......dlmmmmmmkdlmmmmmksmmmmkkkmmmldd.........|.....dlmmmmmkddlkkkkkkkskkkkklmmmmmlld........|....dldlllmkd..dlmmmmmksmmmmmklmmmmmmld.......|....dlllllld...dlmkkkkkskkkkmkddlmmmmmld......|....dlmmmmkd....dlmmmmksmmmmkd..dlmmlldld.....|...dlmmmmkd.....dlmkkslkmkksld...dlllllkd.....|...dlmmmGgd.....dmkkkskkskkksd...dlmmmmkd.....|...dlmmgmkd....dmkslskkkkslmksd...dlmmmmld....|...dlmmqmkd....dmslskksskkslmsd...dlgGmmkd....|..dlmmmmkd....dmdlkmsdmsdmsdgdmd..dlmmgmkd....|..dlmmmmmld..dmddgGsldmsdlmGqddmd.dlmmqmkd....|...dlmmmmkd...d.dqmlkdmsdlmmdd.d...dgmmmmld...|...dlmmmmkd.....dmgmkdmsdlmmmldd...dlmmmmkd...|...dlmmmmkd...ddllmmkddddlmmmmlld..dlmmmmkd...|...dldldld...dllmmmmkd..dllmmllkd..dlmmmmkd...|..dlddlddld..dlllmmkd...dlmmkdlkd..dlmmmmkd...|.dld.dld.dld.dlklllld...dlmmkddd....dldldld...|dld..dld..dld.ddlmmkd...dlmmmldd...dlddlddld..|dld...dld.dld..dlmmkd...dlmmmmlldddld.dld.dld.|.d.....d...d...dlmmkd..dlmmmmmmmllld..dld..dld|.............ddlmmmkd.dlmmmkdlkdlmllddld...dld|...........ddllmmmmkd..ddddd.dd.dddd..d.....d.|.........ddllmmmmmmmld........................|........dllmkdlkdlmmmld.......................|.........dddd.dd.ddddd........................","..............................................|..............................................|..............................................|.................d.d......d.d.................|................dldld.dd.dldld................|...............dldldldlldldldld...............|................dlmlmlmmlmlmld................|...............dlmmmmmmmmmmmmld...............|..............dlmmmmkkkkkkmmmmld..............|..............dlmmmmmmmmmmmmmmkd..............|..............dlmmmmmmllmmmmmmkd..............|..............dlddddddmlddddddkd..............|..............dldaAdddmmdddAadkd..............|..............dldddAadmmdaAdddkd..............|.........d....dlddddddmmddddddkd....d.........|........dGd...dlmkmmmmmmmmmmkmkd...dGd........|........dmd...dlmkmmmmmmmmmmkmkd...dmd........|.......dGkmd..dlmddddddddddddmkd..dmkGd.......|........ddmd..dlmdedededededdmkd..dmdd........|......dd..dmd..dlddedededededkd..dmd..dd......|.....dGmdddmd..dlddddddddddddkd..dmdddmGd.....|......ddmmmkmd..dlmmmkmmkmmmkd..dmkmmmdd......|........dddddmd.ddmmmmkkmmmmdd.dmddddd........|............dmddlkddmmmmmmddlkddmd............|.............dmgGmmkddksddlmmGgmd.............|............dlgmmmllmkkslmllmmkgd.............|...........dlmlqmkkkkkkskkkkkkqmld............|..........dlmmmkllmmmmksmmmmllkmmld...........|........ddlmmmmkkkkkkkkskkkkkkkmmmldd.........|.......dllmmmmmklmmmmmksmmmmklmmmmmlld........|......dlmmmmmmklkkkkkkkskkkkkklmmmmmmld.......|.....dlmmmmmkdddlmmmmmksmmmmmkddlmmmmmld......|....dldlllmkd..dlmkkkkkskkkkmkd.dlmmlldld.....|....dlllllld....dlmmmmksmmmmkd...dlllllkd.....|....dlmmmmkd....dlmkkslkmkksld...dlmmmmkd.....|...dlmmmmkd.....dmkkkskkskkksd....dlmmmmld....|...dlmmmGgd....dmkslskkkkslmksd...dlgGmmkd....|...dlmmgmkd....dmskskksskkslmsd...dlmmgmkd....|...dlmmqmkd...dmdgdmsdmsdmsdgdmd..dlmmqmkd....|..dlmmmmkd...dmddqGskdmsdlmGqddmd..dgmmmmld...|..dlmmmmmld...d.ddmmkdmsdlmmdd.d...dlmmmmkd...|...dlmmmmkd...ddlmmmkdmsdlmmmldd...dlmmmmkd...|...dlmmmmkd..dllmmmmkddddlmmmmlld..dlmmmmkd...|...dlmmmmkd..dlllmmkd....dlmmllkd..dlmmmmkd...|...dldldld...dlklllld....dlllllkd...dldldld...|..dlddlddld...ddlmmkd....dlmmkdd...dlddlddld..|.dld.dld.dld...dlmmkd....dlmmkd...dld.dld.dld.|dld..dld..dld..dlmmkd....dlmmkd..dld..dld..dld|dld...dld.dldddlmmmkd....dlmmmldddld.dld...dld|.d.....d...ddllmmmmkd....dlmmmmlldd...d.....d.|.........ddllmmmmmmmld..dlmmmmmmmlldd.........|........dllmkdlkdlmmmlddlmmmkdlkdlmlld........|.........dddd.dd.ddddd..ddddd.dd.dddd........."],
  };
  const IW16_FR: Record<string, HTMLCanvasElement[]> = {};
  const iwia16On = (): boolean => IW16_ST.indexOf(STAGES[stageI].id) >= 0;
  const iwV16 = (): boolean => iwia16On() || STAGES[stageI].id === "c5" || STAGES[stageI].id === "boss";
  function iwia16Frame(anim: string, t: number): HTMLCanvasElement {
    if (!IW16_FR[anim]) IW16_FR[anim] = IW16_DAT[anim].map((r: string) => spr(r.split("|"), IW16_PAL));
    const fr = IW16_FR[anim];
    return fr[Math.floor(t * (anim === "walk" ? 7 : 1.8)) % fr.length];
  }
  // (x, y) = centro de los pies; la ultima fila del sprite cae en y, igual que Etsa
  // opción C: Iwia v16 a 2× entero (102 px visibles). Pies en (x, y). Sin suavizado.
  function drawIwia16(x: number, y: number, t: number, anim = "idle"): void {
    const sc = 2;
    g.imageSmoothingEnabled = false;
    const im = iwia16Frame(anim, t);
    const dw = im.width * sc, dh = im.height * sc;
    g.drawImage(im, 0, 0, im.width, im.height, R0(x) - 23 * sc, R0(y) - (dh - 1), dw, dh);
  }
  // retrato 40x40: cabeza a 2x entero (recorte de 20x20 del cuadro de quieto)
  function portraitIwia16(x: number, y: number): void {
    g.imageSmoothingEnabled = false;
    g.drawImage(iwia16Frame("idle", 0), 13, 3, 20, 20, x, y, 40, 40);
  }
  // Iwia de la pelea final: mismo sprite v16 de la cinemática inicial, a 3× entero. Animaciones por transformación.
  const iwTint: Record<string, HTMLCanvasElement> = {};
  function iwTinted(im: HTMLCanvasElement, key: string, col: string): HTMLCanvasElement {
    if (!iwTint[key]) { const c = document.createElement("canvas"); c.width = im.width; c.height = im.height; const x = c.getContext("2d") as CanvasRenderingContext2D; x.drawImage(im, 0, 0); x.globalCompositeOperation = "source-atop"; x.fillStyle = col; x.fillRect(0, 0, c.width, c.height); iwTint[key] = c; }
    return iwTint[key];
  }
  function drawIwiaBoss(fx: number, gy: number, alpha: number): void {
    const moving = Math.abs(iwTgt - iwPos) > 0.5 && iw.st !== "dead", anim = moving ? "walk" : "idle";
    const fr = Math.floor(sT * (moving ? 7 : 1.8)), im = iwia16Frame(anim, sT), sc = 3, dw = im.width * sc, dh = im.height * sc;
    const sq = clamp(-iw.arm, -1.6, 1.6) * 0.035 + (iw.st === "atk" && iw.atk === "slam" ? -0.06 : 0);
    const inh = iw.st === "atk" && iw.atk === "inhale" ? 0.04 * Math.sin(sT * 30) : 0;
    g.save(); g.globalAlpha = alpha; g.imageSmoothingEnabled = false;
    g.translate(R0(fx), R0(gy)); g.rotate(iw.lean * 0.012); g.scale(1 - sq * 0.5 + inh, 1 + sq);
    if (iw.ph === 2) { g.fillStyle = `rgba(150,60,220,${0.16 + 0.08 * Math.sin(sT * 4)})`; ell(0, -dh * 0.45, dw * 0.55, dh * 0.5); }
    g.fillStyle = "rgba(0,0,0,0.35)"; ell(0, 0, dw * 0.38, 5);
    const x0 = -23 * sc, y0 = -(dh - 1);
    g.drawImage(im, 0, 0, im.width, im.height, x0, y0, dw, dh);
    if (iw.ph === 2) { g.globalAlpha = alpha * (0.22 + 0.1 * Math.sin(sT * 6)); g.drawImage(iwTinted(im, anim + fr % 4 + "p", "#a040ff"), x0, y0, dw, dh); g.globalAlpha = alpha; }
    if (iw.fl > 0 || iw.hurt > 0.08) { g.globalAlpha = alpha * 0.65; g.drawImage(iwTinted(im, anim + fr % 4 + "w", "#ffffff"), x0, y0, dw, dh); g.globalAlpha = alpha; }
    // ojos encendidos al preparar un ataque; boca abierta al rugir o aspirar
    if (iw.st === "wind" || iw.st === "roar" || iw.rage) { const eg = iw.st === "wind" ? 0.5 + 0.5 * Math.sin(iw.t * 24) : 0.8; g.fillStyle = `rgba(255,${iw.ph === 2 ? 80 : 190},30,${eg})`; g.fillRect(x0 + 18 * sc, y0 + 11 * sc, 2 * sc, 2 * sc); g.fillRect(x0 + 26 * sc, y0 + 11 * sc, 2 * sc, 2 * sc); }
    if (iw.mouth > 0.35) { g.fillStyle = `rgba(${iw.ph === 2 ? "200,80,255" : "255,110,40"},${Math.min(0.85, iw.mouth)})`; ell(0, y0 + 18 * sc, 13 * iw.mouth + 4, 3 + 5 * iw.mouth); }
    if (iw.arm2 < -0.5) { rect(x0 + 40 * sc, y0 + 6 * sc, 8, 8, "#6a4a28"); rect(x0 + 40 * sc, y0 + 6 * sc, 8, 2, "#9a7448"); }
    g.restore();
  }
  function iwiaDraw(x: number, y: number, s: number, arm: number, arm2: number, mouth: number, sil: boolean, fl: boolean, alpha: number): void {
    g.save(); g.globalAlpha = alpha; g.translate(R0(x), R0(y)); g.scale(s, s);
    const ph = iw.ph === 2 ? 2 : 1, t = sT, trans = iw.trans || 0;
    const IP: Record<string, number[]> = { K: [14, 11, 16], k: [28, 21, 25], B: [42, 32, 38], h: [58, 46, 51], H: [78, 64, 70], V: [70, 20, 120], v: [160, 80, 255], w: [208, 144, 255], e: [255, 255, 255], f: [210, 200, 205], s: [18, 14, 20], S: [38, 32, 46] };
    const rgba = (c: string, a: number): string => {
      let r = IP[c][0], gv = IP[c][1], b = IP[c][2];
      if (fl) { if (c === "e" || c === "w" || c === "v") { r = gv = b = 255; } else if (c === "K" || c === "k") { r = 180; gv = 170; b = 175; } else { r = 220; gv = 210; b = 215; } }
      else if (sil) { r = gv = b = (c === "K") ? 0 : 8; }
      return a >= 255 ? `rgb(${r},${gv},${b})` : `rgba(${r},${gv},${b},${(a / 255).toFixed(3)})`;
    };
    const dot = (px: number, py: number, c: string, a = 255): void => { if (a < 18) return; g.fillStyle = rgba(c, a); g.fillRect(Math.round(px), Math.round(py), 1, 1); };
    const ell = (cx: number, cy: number, rx: number, ry: number, c: string, a = 255): void => {
      rx = Math.max(0.5, rx); ry = Math.max(0.5, ry);
      for (let yy = Math.floor(cy - ry); yy <= Math.ceil(cy + ry); yy++) for (let xx = Math.floor(cx - rx); xx <= Math.ceil(cx + rx); xx++) if (((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2 <= 1) dot(xx, yy, c, a);
    };
    const stamp = (x0: number, y0: number, x1: number, y1: number, r0: number, r1: number, c: string, a = 255): void => {
      const dx = x1 - x0, dy = y1 - y0, L = Math.hypot(dx, dy) || 1, steps = Math.max(4, (L | 0) + 3);
      for (let i = 0; i <= steps; i++) { const u = i / steps, r = r0 * (1 - u) + r1 * u; ell(x0 + dx * u, y0 + dy * u, r, r * 0.85, c, a); }
    };

    const IW_PAL: number[][] = [[12, 9, 11], [24, 17, 19], [40, 30, 32], [56, 43, 44], [74, 58, 56], [92, 74, 70], [112, 93, 87], [134, 115, 108], [156, 138, 128], [168, 152, 140], [72, 28, 96], [160, 80, 255], [208, 144, 255], [232, 220, 214], [255, 255, 255]];
    const IW_VIO = [11, 12, 13];
    const IW1P: { w: number; h: number; fox: number; foy: number; dat: string }[] = [
      { w: 174, h: 130, fox: 87, foy: 127, dat:
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAWEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAWEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWYQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFmYRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWYRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAWYRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEYEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABGBEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEQAA" +
        "ARAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERAAEREA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREQAAAAEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERETMxEAFlEQAAAA" +
        "AAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREQAAABERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERQzMzERYWYQAAAAAAAA" +
        "ERAAAAAAAAAAAAAAABEAAAAAAAAAABERcREAAAAREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWREEzFVUREYYRAAAAAAAAEREA" +
        "AAAAAREQAAAAAREQAAAAAAAAARExEQAAAAEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREUQREURDWIhxAAAAAAAAFEEQAAAA" +
        "ERVhEAAAARVRAAAAAAAAETUREAAAABERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREQARQ0GIhREAAAAAAAEUQQAAABFVVU" +
        "EQAAARMREAAAAAABFTEQAAAAARgRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAABFESIgUEAAAAAAAEVUQAAABVlVURxAA" +
        "ARYXEQAAAAABMREAAAAREZEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFERIREEQAAAAARFVEQAAEVVmhVUREAABFB" +
        "ERAAAAARRBAAARERYREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARiEREREEQAAAAERFREAABFFVmiFVREBABF4iBAA" +
        "AAARMxEBERFVERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREAAAAAAAARGIRFRBEAAAABEzNREAABFEVmd1ZmEREAEWiBEAAAAR" +
        "QUERFDRBEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREVEREQAAAAABEYVVRxAAAAABMzMRAAABFEdmd2ZmFmEQAVUXEAAAABE0RE" +
        "NBQRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERZFVRERAAAAAAAVVVUQAAAAABM0NBEQABEVd3VWZmZmYQEVVXEAAAABFBRBMREQ" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFWRhERVVVREAAAAAEVVVUQAAAAABREREERERRFV3d1ZmZmYRFEQRAAAAABFEQVEREAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABdWERERFUVREAAAAAEVVVURAAAAABFEREQ1FERVVXd3VjNmZRVEEQAAAAAAETMxEAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREQAAEUREEAAAEQEVVVURAAAAAAERQURVUURVVXd3ZRM2YVVUEQAAEQAAFVURAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEAAAAAAUVEEQABERGIFEFhAAAAAAABE1VVREVVVXd2VTNVVBFVURABERABFVURAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARVVURERM1iIFEZhEQAAEQABFFVVVFFEVXdlVVVVRERVVxABERABFVURAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVVVUTMxETE2ZlURERERAAEVVmUXYURVaIVWFmRBRVUQABERARVVQRAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBVVVVVERmYzMzZmVUQRURAAEWZmQXdRFVWIhmYWZEVVEQARMxEUVVVBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAABERFVVVREJGZWZmZlZRMjFhEBEWZkRndmYViIZmUWYURWEQAVE1VERVVBEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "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" +
        "UzM0REaGZmYRAAAAAAAAABFEVWZmZmVEQUIjMyMzMyIhFFRVVVVEREd3Znd3mVMxE0RENERWZhYRAXcRAAARZVURAAABAAAAAAAAAAAAAAAAABERERM1VTM0" +
        "QURVZmYQAAAAAAAAABFVVWVmVVNDMUQTMzMzMzI0QSIlXLREVNd3ZXd3ZDM0EzRDRERmZmYRABEQAAARZmUREAAREAAAAAAAAAAAAAAAARFREREzVTNEZEM1" +
        "UVEQAAAAEREAABFVVVVVVTMzFBMzMzMzNFVEREQkS7RFXcx1VVEVUzRBETM0RERmZmYRAAEAAAAWZmZmEQEREAAAAAAAAAAAABEQAVVRVlETVVNGZDM1VUEA" +
        "AAARETERARRVVVVVVDMzFxFhMzMzREVUREREEURIjTzFUSIVM0QRARM0RENmZmYRAAAAAAARZmZncRFREAAAAAAAAAARERERAVVRFhFVVVV3UzNGVUEQAAER" +
        "VTMxETM1ZmVVMzMzMQETEzM0REVURERERBRIhEvFUiVVNFZhABM0RDNWZmZhAAAAAAABFmZlRBRRAAAAEREAAAEREVdhAVVVERVVVER1VTNmVUQRABExRVNV" +
        "EzM2ZmVDMzREEQAUE0MzREQzNERETERNRETMZlVVVmZhABNERDRVZmZhEAAAAAABVWEVMzURAAABEREQAAEURRFhARVVURZTNEREREZlUUZRERM0RFVVETQz" +
        "ZmQzQ0RBEQARNEQzMzQzM0REM0RNxETcZml3eGYRABE0RERmVWZlEAARAAARVREREREQAAABFRVxAAEUQRERABVVWIVDNEREREZmVWZlEVM0RVVVVEQzZmRE" +
        "RERBEQABQUREQzNEM0QzNES83b2xVpl3iGYRABE0VERGZVVTEQEREQEWYRAAEQAAAAAAEXFhEAAREQARABFVVVUzMURERERmZmZVVhVEVmVVQUQ2ZkNEREQU" +
        "EQABUURERDNEM0MzRETFTNtVVVd5iHEQAAFFREMzVVUyIRFVURFWYRAAAAAAAAAAARVmEQARYRAAAAEVVVMzE0REQzREZmVFVmVVZmZlVRVVZDNEREFBEAAB" +
        "VSREQzMzRDM0REVmREVVVRaZhhEQABExREQzNUQzIxRVVVFmYRAAAAAAAREAABFmYRABFhEAAAAVVVMRERFERDREVmREZmZVVmZmZVERVEREFEERAAABUSIU" +
        "MzNkRDNEREZmZEZlVVFWYWEQABFBREQzREMzMzRVVVZmEQAAAAABEREQABFmZhEAFmEQAAEVVRERABEURERVREREVmZmZmZmZmURVSREREERAAABYWVRMTNm" +
        "QzNEERZmZmZlVRFVFREAAAEUEURDREMzMxRVVWdmEQAAAAARFEQRAAEWZhEAEUEQAAEVVRAAAAARRERURERFVVZmZmZmZlVRVSIjEWFhAAABFFFhFDFmMzIi" +
        "ERZmZmZlVRYVERAAAAEUVBM0RENERERWZmd2YRAAAAEVFEQRAAFWVVEQEVEQAAAXURAAAAABFBQURERVVVVmZmZmVVd1VDIzEVQRAAAAFXgRETESEzMiNEFm" +
        "ZmVVEWERERAAAAEVZRE0REM0RERWZmZmRBEAAAEVVERBEBFERVEQEVUQAAABVhEAAAAAEViIFEVURFZmZnZmVVd0REMWEUQRAAAAETEQARESIjMzNERGZmUx" +
        "IUEBEQAAAAEWYREURDMzRERmZmZWZEEQAAARFVNFERhEREEAEVURAAABFlEQAAEQERiIiGMzREVWRHdVVXdEREM0EUQQAAABZkEQABFRIjMzM0REZkESIhEA" +
        "AAAAAAAWYQARRERBREZmZmZVZVEQAAERFFM1UYhERBEAFVVRAAAAEREQABERFViIiIgxNERERFVVVVVUREMzFVcQAAARZmEQARmRMiMzM0RERBMyIRAAAAAA" +
        "AAAREQARREREVUREVVVVVVEAABGIFERFWIFVZBEAFURRAAAAAREAABVhEzaIiIiIMzREREVVVVVEQUMzFVEAAAAWaHEQARVRMzMzMzQxMzMyWBEQAAAAAAAR" +
        "EQARREREhVREVVVVVREAABiIFEIkGBVVZhEBdmQRAAAAAAAAARUVUzOIiIiIM0NEREVVVURDNEQziHEAAAEViIEAARFzMzMzMzMzMyIxiIERAAAAAAARgRAU" +
        "FUREiGVERFVVVVEQARUXEUJFGIVWZmEBZmYRAAAAAAAAABFhVDOIiIiIQ0NERERVVEVTQzRDiBEAAAEXGBEAEYEVEzMzMzMzMyIxiIdREAAAAAABFxAURVRE" +
        "VmZURVVVZmEQAWFmERNVVoVWZlERZmYRAAAAAAAAAAEVREOIiIiIRDRDNERFVVVERDQxURAAAAEREREBEXiIMzMzMzNDMzMxiGEUEAABERARgRARRFRFVVZm" +
        "VVVmZmYRARFhFxM1VVVVRlUVZmYRAAAAAAAAAAAVVEGIiIiIRFVVM0RVVVREREMzEQAAAAARARARMRGFEzMzMzNEM0MxRBQVEAAREREYgRABdERFVVVmZmZm" +
        "ZmZhEURVFxEzVFVVRFVVVWYQAAAAAAAAAAARVVIoiIiERVVVMzVVFVM0REQzEAAAAAAAAAARNEREMzM0QzM0REMhREQVEREUREGIEQAAEURGVERlZmZmZmYW" +
        "ERVUERQzIkVUFVFVVREAAAAAAAAAAAARVVIlGIhEVVVEREVViIM0RERBEAAAAAAAAAARNEREMzMzRDM0REIiRERFURREREFhEAABGIRGZURFVWZmZmZmVVRE" +
        "UVUSJEVERVVVFRAAAAAAAAAAAAAVVVVVVFVVVVRERERYiHE2RERBEAAAAAAAAAABE0REQzMzRERERDM0REQiURFEREUWEQABGIRFZlREVVVVVWZFVVREd1VE" +
        "QUREZlVVURAAAAAAAAAAAAARVVVVVFVVVVRBREVoiBVmZhRBEAAAAAAAAAABEzQ0RFMzNERERDNEQREiVVVERRVlEQABiBVVVVRDRVVVVVZEFVREd1U0RERE" +
        "ZVVTMRAAAAAAAAAAAAABFVVVJVVVVURERBZoiFRmYRRBEAAAAAAAAAABEzMzNEVUREQzRDM0MzREVVVURVZVEQABERFVVVVEMzRFVVZERVVVd3MzRVVDNFUz" +
        "MQAAAAAAAAAAAAAAEVVVUlVVRFREQRERiERGYWRRAAAAAAABEQABE0RDM0RVREUzREMzM0REVVVURmVTMRAAEQEVVVVVQzRFVVZlVERWhxUzRFYTM1UTEQAA" +
        "AAAAAAAAAAAAEVVVIiVURVVUEQEBGDM1UWYRAAAAAAAXcRARRERDNEREZlVEREQzM0REVVVUVlVVMREAAAARVVVWZERGZVZlRERIiFVVVmZREREREAAAAAAA" +
        "AAAAAAAAEVVVF1NERVVREAAAETM1FmYRAAAAAAERGBEURERDM0RERmVUREMzMzRFVVVVZVVVVVEQAAAVVXVWZURmZVVVRERIhFVVVWURARERAAAAAAAAAAAA" +
        "AAAAAVVRERFEVVURAAAAETNEFmYQAAAAABE0SIVERVQzMzRERVVURDMTMzNVVVVmZlVVVVUREQARVXdVVURmFVVVU0REQzVVVVURAAAAAAAAAAAAAAAAAAAA" +
        "FXYRkQFEVVEQAAAAARRFVVEQAAAAABRERGFERFUzRCJERVVVRDMzMzNVVVVWZlVVVVFVERFhVXd1VUQVVVVEQzQzMzMRY1EQAAAAAAAAAAAAAAAAAAAAAREA" +
        "EAAREVEQAAAAEWRFVREAAAAAARRERGZmREVUM0I0RFVERDMzMzNFVVVWZVVVZmZlFVERVXd3EREVVWZERENFUzMxERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAR" +
        "FhURAAABFmVVERAAAAAAARVVVWZmRGZkQ0M0RFVERDMzQzM2ZVVVVVVVZmZmVhUVVWZmERF2ZWVVWIVVMzMxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEVUR" +
        "AAAWZlVVEQAAAAAAAVVWVWZmVWZkRDM0REVEQyIzRDM0RERVVVVVVmZmZmVRVWZhF3EWhVVVVYZSMzMxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEVEQAAAW" +
        "YRVVEAAAAAAAEVVWZmZlVWZEREQ0REREMyJEREMzM0RFVVVVVWZmZlRRVWZhF3EYiFVVQREREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFhURAAABERVV" +
        "EAAAAAAAFRVWZmZlVmVEREREREREMiNEREREMzRERFVVUVZmVUVRVWYRcRFYgRVVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFhURAAAAABVVEAAA" +
        "AAABFVVmZmZmZmREREREREQzIkQ0RERDM0REQzNVRRRERERRZmaBERgYERFVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREQAAAAARZWEQAAAAAB" +
        "FVVWZmZmZmREREREREMyJEQ0RERERDQ0RDMxRBREREQxZ2iBGIFREAEVgQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEAAAAAARZmEQAAAAABZlVV" +
        "ZmZmZmREREREREMSFERDNERERDM0REM0REREREQRF3eBGIERAAF3gQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARZmEAAAAAARZmVWZmZm" +
        "ZmVEREERQ0IxMUQzM0RERDERQzM0RERERCEQEWZ4iIEQAAEXkQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARZhEAAQAAARZmZmZmZmZmRV" +
        "RBEBERERFEQTMTREQ0RVEzM0REVEQiEAEWZmZhEAAAEXEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARYRAAERAAEWZmZmZmZmVlRVURAA" +
        "EREAEUFRQUQRQzUUMzNERFVERBEAEVaGZhAAAAEWgQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARQRABERAAFmZmZmZmZmVWVEEQAAAAAA" +
        "FxVkFEFEQREUMzRERFVERBEBFVUWZhAAAAEVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEUQRABERARFmZmZmZmZmZVZEEAAAAAAAAWYV" +
        "FhERFmVEEzRERFVERBEBFVcXcRAAAAAVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARFVQRABFhERZmZndmZmZmVVUzEAAAAAAAAWYXURAB" +
        "FREUQ0RERERERBEAEXcXcRAAAAARQQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEXVVYQABFmZmZmZnZmZmZVVVMxEAAAAAAAAWYUEQABFFVE" +
        "Q0REREREFxAAEXd3EQAAAAABcQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABF3hVEAARVmZmZmZmZmZlVVVVERAAAAAAAAARZEEQABFFVEVDRE" +
        "RERBYQAAARZmEQAAAAARYQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERh4gREAARVmZmZmZmZmZVVlVREQAAEQAAAAABEREAABFFVFVERDRBRE" +
        "EQAAARZhEAAAAAARYQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEYiBERAAEVV2ZmZmZmZmZWZmURAAABERAAAAABFREAABFERVREUzNBQREAAA" +
        "ARZhAAAAAAAREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERWIEREAAAEVd2ZmZmdmZmVmZlURAAABERAAAAARVRAAABFEVVVVUzNFURAAAAAWZR" +
        "EAAAAAAREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVVVEQAAABFVdmZmVWdmZlZmZFVRAAAVVRAAAAFVFRAAABVVVVVVZVVVUQAAAAAWZlURAA" +
        "AAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVURAAAAAVVWZmVWZWd2ZVVVRFUQABEVVRAAAAAVUQAAAVVVVVVVZmVVEAAAAAERZmVVEAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVVVEAAAAAAVVWZmVWZmZmVVVVVVEAAVVVUQAAAAAVUQAAFVVVVVVVVVZlEAAAABVRV3dVEAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVVRAAAAAAFVV3d2ZlZmZmZ2ZVVVEBFXVVEAAAAAF1UQABVRVVVVVmVlZVEAAAAVUQF3dVEAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVVVEAAAABVVd3dmZlZmZXd2dVVREVVxERAAAAAAFVFREBVVVVVVVWZlZVUQAQFVEAF3VVEAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAABVVFVEAAAABVXd2ZVVmVmVXd3dVVRVVVRAAAAAAAAARUVURVWZlVVVWZmZlURFRFVEAFVVRAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAVVRVRAAAAEVV3d2VVVlZVVmd2VVVVVXdRAAAAAAAAAAFVVVVWZlVVVVZmZlUVVVVRABVVUQAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAVUVFVEAABVVV3dmVVVWVVZmZlVVVVVXVRAAAAAAAAABFVVVVVVVVVVVdmZmVVVVEQARVVVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAVVRFVERAVVVVXZVVVVVV3dlVVVVVVVVUQAAAAAAAAABFVVVVVVVVVVVV2d2VWZVURFVVRFVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAVVVFVVVFVVVVVVVVVVVd3d1VVVVVFVVEQAAAAAAAAABVVdlVmVVVVd2ZndmZmZlVVVVVBFVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAABFEFEREREREREQRRBRHd0REREQRQUREQQAAAAAAAAAURXdmVmZEVXd3ZndmZmZlREREQUREERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAARFEREREREREQUQRREREQURERBEBR1QQAAAAAAAAABEUVmVWREZ3d3ZnREdldldHREQURBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAFERERERERERERERERERERBEQAAEWQQAAAAAAAAAAFlEREURGFmERd2REERRBQVZEQUQQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAR" +
        "EREREREREREREREREREQAAAAABEAAAAAAAAAAAARAAABE0ERAUVmERAAEQEBYREBEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARAAABEVYQAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" },
      { w: 177, h: 137, fox: 88, foy: 133, dat:
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABYRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAWERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWYRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFmYREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEWYREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEWYREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEYERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABGBEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAABERAAAREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAREREREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAABERETMxERFlERAAAAAAAAARAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREREREREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAARERQzMzERYWYRAAAAAAAAEREAAAAAAAAAAAAAABEQAAAAAAAAABERcREREREREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAEWREEzFVUREYYREAAAAAAAEREQAAAAARERAAAAARERAAAAAAAAARExERERERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "EREUQREURDWIhxEAAAAAAAFEERAAAAERVhEQAAARVREAAAAAAAETUREREREREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAER" +
        "ERERERQ0GIhREQAAAAAAEUQRAAABFVVUERAAARMREQAAAAABFTERERERERgREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERER" +
        "ERERFESIgUEQAAAAAAEVURAAABVlVURxERERYXERAAAAABMREREREREZEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERER" +
        "ERFERIREERAAAAARFVEREREVVmhVURERERFBEREAAAARRBERERERYRERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERAAAAAR" +
        "iEREREERAAAAERFRERERFFVmiFVRERERF4iBEAAAARMxERERFVEREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERERAAAAARGI" +
        "RFRBERAAABEzNRERERFEVmd1ZmEREREWiBEQAAARQUERFDRBEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREVERERAAAAAREYVV" +
        "RxEQAAABMzMRERERFEdmd2ZmFmEREVUXEQAAARE0RENBQREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEREWRVURERAAAAARFVVVER" +
        "EAAAATNDQRERERFXd1VmZmZmERFVVxEQAAARQUQTEREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVkYREVVVUREAAAARFVVVERAA" +
        "AAAURERBEREURVd3dWZmZmERREEREQAAARREFREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAXVhERERVFUREAAAARFVVVERAAAA" +
        "ARRERENRREVVV3d1YzZmUVRBEREQAAAREzMREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERERFERBEAABERFVVVERAAAAAR" +
        "EUFEVVFEVVV3d2UTNmFVVBERERERERVVEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERERFFRBERERERiBRBYRAAAAARER" +
        "NVVURFVVV3dlUzVVQRVVERERERERVVERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREAAAABFFRBERERERiBRBYRAAAAARERNV" +
        "VURFVVV3dlUzVVQRVVERERERERVVERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVVVERETNYiBRGYRERERERERRVVV" +
        "RRRFV3ZVVVVUREVVcRERERERVVERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVVVVVEzMRExNmZVERERERERFVZlF2" +
        "FEVWiFVhZkQUVVEREREREVVUERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVVVVVREZmMzM2ZlVEEVERERFmZkF3UR" +
        "VViIZmFmRFVRERETMRFFVVQRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERVVVURCRmVmZmZWUTIxYRERFmZEZ3ZmFY" +
        "iGZlFmFEVhERFRNVREVVQREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEVFVM0VUM0RFVmZmVlUzNEFxEWZhRBd3ZmZmaG" +
        "ZFVmREVmcRFBVVRVVUMREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARVVVTM0VBFERFVEEzNVM1VRYRZmdURXiGZnZmdmRE" +
        "VEVVVVFhEVVVVTMTEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEURUUTMREREURVVEQzMzRVVURoczVERnh3Z2dmZmREVm" +
        "VTNRFhQVVUQzEREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREAAAAAAAAAAAABERVERBERERERRDREMyMzNVVUQXdzNERGd3d3ZmZmZEVmVT" +
        "NBERQUVEQRERERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERAAAAAAAAAAABEREREREREREREzMzMyIzNVVUM3dxM0QTMXd3dmZmZlVVUxRE" +
        "QUREVEEREREREREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARGIgREQAAAAAAAAERERERERERERERcTMzMzIjNVVUIhEREiRDM2cXhmZmZmYRMzRBRE" +
        "RFUyEREAABEVVREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERiIiBERAAAAAAABEYERERERAAAREYhhMxEzMzRWVEIiEiIiJEERERiGZmZmERMjRERERV" +
        "UTERAAABFRURURAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEYiBiIgREAAAAAABGIEREREQAAARiIiHEYUzMxRGZUQSIyIiFEQUVWEWZmZWYRE0REREVURB" +
        "ERAAABEVEVEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABaIgRGIgREAAAAAABEREREREQAAARGIiIYYgzM0REVVVSIzIjREQT8fYVVmVvYTEzNERERERBER" +
        "AAABFVFxdhEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABeIEYiIgREAAAAAABEREREREQAAARgRcWFhESETRBQ1VVMTMzRERBUx9BVlVWEUExNERVRBRIERAA" +
        "ABFYERgREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABeIEYiIgREAAAAAABEREREREQAAARgRcWFhESETRBQ1VVMTMzRERBUx9BVlVWEUExNERVRBRIERAAAB" +
        "FYERgREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABGBEYiBEREAAAAAABERURFVERAAAYF1ZmZmYiMxM0MzVVMzMxMURmEUURZmERFDMzNDRVREVhYRERERM4" +
        "gYiIEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREYEREREAAAAAABFFNRVVYRERGIV2ZmZmVVMzMxMzQzRDMxFGZlURd3f2d1UyMzMzVUFEEUURERFEMUGI" +
        "EREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF3EREREREREAAAAAABVVEREVFhERGFV3ZmZWZVMTIjMzQzQRESERZlVnd3d3d3UiMzMiVUEURBMzFEREE0aIER" +
        "EQAAAAAAAAAAARAAAAAAAAAAAAAAAAABFxERERERERERAAAAASUREREUREERZVVVVVVWZmYzIjM2ZmZmESJEERZnd3d3ZhEzMiMiM0FVRTM1RERBQREYgREQ" +
        "AAAAAAAAAAEREAAAAAAAAAAAABEREXdxEREREREREREAAAEVUREREWRERGZlVmVVZWZmZlMiNFVmZmYhEUQRVnfnZ2ZDMzIiIiNBFVVVVmZEEUERERgREQAA" +
        "AAAAAAAAEREAAAAAAAAAAAARERFndxERERERESIhEQAAEVERERFGFDNBdmZmZVZmZlVlVCMVVWZWYSMVQR5VZmZuUzMyI0QiRERFVVZmYVZhERERGBEQAAAA" +
        "AAAAABEREAAAAAAAAAAAAWcRFogRERERERQyIREQAAEREREVYRZTMXdmZmZlZmZVVVVEEVVWVWYjFVUzEUER5TMRE0REREREREVVZhSIEREREREREQAAAAAA" +
        "AAABEREAAAAAAAAAAAEXcRZogRERERREVEEREQAAERERFUVWFVd3d2ZmZmZmZVVVVURFFURDMyFVUzMRIiIhMxFmRERVVVRFVURESBEREAAAEREAAAAAAAAA" +
        "ABEREAAAAAAAAAAAFmh2ZmYREREURERBEREQAAERERZhERERd3ZmZmZmZmiFVVVURmUzFEMyIRVVMyIiIhIxFmNERVVVREFERURBEREAAAAAAAAAAAAAAAAB" +
        "ERAAAAAAAAAAAAFmiGZmEREREURmQREREQAAEREWYRERERZ2RFVohmdoiGVVVlVmZEFEIiI1VmMSIiIiMzIhFERFZkREREVVNEEREAAAAAAAAAAAAAAAARER" +
        "AAAAAAAAAAABZ4hlZhERERRGZUQRERERERERYXERERFmZUVViGZlaIiDNWZlZmREREMyMxFmZBEREuMzI2ZlRGZEVUVVVTMzEREAAAAAAAAAAAAAABERERAA" +
        "AAAAAAAAABF4hVVhERERZmZERREREREREWZhEREREWZTRVVVVlVWYzNFZkZmVFVDEzMxER5lXlFBIzNGZVVmVVVVVogTMxMREQAAAAAAAAAAAAABEREAAAAA" +
        "AAAAAAABd4hVVRERERZmZEQXEREzEREREREAABEVZjNVVVZmVTITM1ZVZlVVVUMzMzMRVmZlVCIhNmZVVXVVVVZoYRMzM0ERAAAAAAAAAAAAAREREAAAAAAA" +
        "AAAAABERREVRERERZmZkMngRMxEREREREAABEVVVVlZmZkMiIyMSRVZlVVVUQxMzMzZmZmVRJmZmZmZ3YTVWZmZTMzMzERAAAAAAAAAAAAARERAAAAAAAAAA" +
        "AAABERRGVVEREWZmZkIoiFMzERERERAAABFRVVVmZmQzMzMzIhRVZlVVVUQxMzMzZmZmVRJmZmZmZ2YVVmZnZlETMzERAAAAAAABEREREXERAAAAAAAAAAAA" +
        "ABERRGVVEREWZmZkIoiFMzEREAAAAAABFRVVVmZmQzMzMzISIiZlV1VEREEzMzFohmYWZmZWZmeGEVVmZnZlETMzERAAAAAAABEREREXEQAAAAAAAAAAAAAA" +
        "ERRmZREREVZmaGI4h2YTMREAAAABERUTM1VmZDMzMzMzIhMjNVZ3VEREQTQzMYhGZmZmVVdniBMzVndndmERFVQREAAAAAEREREXdxEQAAAAAAAAAAAAAAER" +
        "FmZEERFFZlWIU0hmZVMREAAAAREYETMURDMzREREQzMzMzM2ZnRERmQ0QzMiITNmZmVVV4gTMzNmZ3dmERF1MREAAAABEVVRGIdxEQAAAAAAAAAAAAAAARM2" +
        "VEVRFFVVWIEiJmVRUREAAAEYiIiFVBQzNERERERDMzMzMzZmRERGREMzQyEzZ3hnZVWIdERDMWd3dRERERUREAAAERVVEREYdxEQAAAAAAAAAAAAAAARM1ZF" +
        "VVRUVVGIgiNmZlEREAAAEYEYiBUURFVEREM0QjMzMzMzWIVERFVERERDRmd4h3d3eHFEREREd3URERETEREAABEVURERERcREAAAAAAAAAAAAAAAARE1ZlVT" +
        "VERVWIgiZmZhEREAAAEREREVVVREVmRENEEiMzMzMzhUVERVVERENHZnd3d5dnYUREM0REVVQREREXERERERVVEREREREREAAAAAAAAAAAAAAAARRFVVUzM0" +
        "RFiIZmZmEREREAAAERERRVVmVWZmREQSMyMzMyIhFFRVVVVERER3dmd3eZUzETREQ0RFUUQRERdxERERFVVRERERERERAAAAAAAAAAAAAAAAARREQVVTMzRE" +
        "RoZmZhEREREAAAEREURVZmZmZURBQiMzMzMzI0QSIlXcREVE13dld3dkMzQTNENEREZmFhERdxERERFlVREREREREAAAAAAAAAAAAAAAAAEREREzVVMzRBRF" +
        "VmZhEREREAAAEREVVVZWZVU0MxRBMzMzNFVEREQkTMRFXd3XVVURVTNEERMzREREZmZhERERERERFmZRERERERAAAAAAAAAAAAAAAAABEVERETNVM0RkQzVR" +
        "UREREREREREREVVVVVVVMzMUEzMzMzREVUREREEURIjdPdVRIhUzRBEREzREQzZmZhEREREAABZmZmYRERERAAAAAAAAAAAAEREAABVVFWURNVU0ZkMzVVQR" +
        "ERERERMRERFFVVVVVUMzMXEWEzM0REVURERERBRIhETNVSJVU0VmEREzREMzZmZhEREREAABFmZmdxEVERAAAAAAAAABEREREQABVVEWEVVVVXdTM0ZVQRER" +
        "ERFVMzERMzVmZVUzMzMxEREzM0REVURERERBRIhETNVSJVU0VmEREzREM1ZmZmEREREAABEWZmVEFFERAAARERAAARERV2EQABVVURFVVURHVVM2ZVRBERET" +
        "FFU1UTMzZmZUMzNEQRERE0MzREQzNERETURNRERN1mVVVWZmERE0RENFVmZmEREREAABFVYRUzNREQAAERERERERRFEWEQABFVVRFlM0RERERmVRRlEREzRE" +
        "VVURNDNmZDNDREERERNEQzMzQzM0REM0RN1ERN1maXd4ZhERETRERGZVZmURERERERFVEREREREQAAEVFXERERRBEREQABFVVYhUM0RERERmZVZmURUzRFVV" +
        "VURDNmZEREREERERQUREQzNEM0QzNETN3dzcFWmXeIZhERETRUREZlVVMRERERERZhEREREREQAAERcWEREREREREQAAEVVVVTMxRERERGZmZlVWFURWZVVB" +
        "RDZmQ0RERBQRERUURERDNEM0MzRETVTd3FVVV3mIcREREUVEQzNVVTIhEVVREVZhEREREREQAAERFWYRERFhEREQAAERVVUzMTRERDNERmZUVWZVVmZmVVFV" +
        "VkM0REQUERERFSREQzMzRDM0REVmRERVVVFpmGERERETFERDM1RDMjFFVVUWZhEQAAAREREREREWZhEREWEREAAAARVVUxEREURENERWZERmZlVWZmZlURFU" +
        "REQUQRERERESIUMzNkRDNEREZmZERmVVUVZhYREREUFERDNEQzMzNFVVVmYREQAAAREREREREWZmEREWYREAAAARVVERERERRERFVERERWZmZmZmZmZRFVJE" +
        "REQREQAAEWVRMTNmQzNEERZmZmZmVVEVUVERERERQRRENEQzMzFFVVZ2YREQAAAREURBERERZmERERQREAAAARVVERERERFERFREREVVVmZmZmZmVVFVIiMR" +
        "YWEQAAEVFhFDFmMzIiERZmZmZmVVFhURERERERRUEzREQ0RERFZmZ3ZhEQAAARUURBEREVZVURERUREAAAARdREREREREUFBRERFVVVWZmZmZVV3VUMjMRVB" +
        "EQAAEXgRETESEzMiNEFmZmZVURYRERERERERVlETREQzRERFZmZmZEERAAARVUREEREURFURERVREAAAABFWERERERERWIgURVREVmZmdmZVV3REQxYRRBEQ" +
        "AAERERERESIjMzNERGZmZTEhQRERERAAARZhERREMzNERGZmZlZkQREREREVU0URGEREQRERVREQAAAAEWURERERERGIiIYzNERVZEd1VVd0REQzQRRBEQAA" +
        "FmQRERFRIjMzM0REZmQRIiERERERAAARZhERFEREFERmZmZlVlUREREREUUzVRiEREEREVVVEQAAAAEREREREREVWIiIiDE0REREVVVVVVREQzMVVxEAABFm" +
        "YRERmRMiMzM0REREEzIhEREREQAAARERERFERERVRERVVVVVUREREYgUREVYgVVkEREVRFEQAAAAARERERFWETNoiIiIgzNERERVVVVURBQzMVUREAABZocR" +
        "ERVRMzMzMzQxMzMzJYEREREAAAABERERFERESFVERVVVVVERERGIgUQiQYFVVmERF2ZBEQAAAAABERERFRVTM4iIiIgzQ0RERVVVREM0RDOIcRAAARWIgRER" +
        "FzMzMzMzMzMzIjGIgREREAAAABGBERQVRESIZUREVVVVURERFRcRQkUYhVZmYRFmZhEQAAAAAAAAABEWFUM4iIiIhDQ0RERFVURVNDNEOIERAAARcYEREYEV" +
        "EzMzMzMzMzIjGIh1EREAAAABEXERRFVERWZlRFVVVmYRERYWYRE1VWhVZmURFmZhEQAAAAAAAAAAEWFUM4iIiIhDQ0RERFVURVNDNEOIERAAARcYERERgVEz" +
        "MzMzMzMzIjGIh1EREAAAABEXERRFVERWZlRFVVVmYRERYWYRE1VWhVZmURFmZhEQAAAAAAAAAAARVEQ4iIiIhENEM0REVVVURENDFREAAAAREREREReIgzMz" +
        "MzM0MzMzGIYRQRERERERGBERFEVEVVVmZVVWZmZhEREWEXEzVVVVVGVRVmZhEAAAAAAAAAAAABVUQYiIiIhEVVUzRFVVVEREQzMRAAAAABERERExEYUTMzMz" +
        "M0QzQzFEFBURERERERiBERF0REVVVWZmZmZmZmERRFUXETNUVVVEVVVVZhAAAAAAAAAAAAABFVUiiIiIRFVVUzNVUVUzRERDMQAAAAAAAAABE0REQzMzRDMz" +
        "REQyFERBURERREQYgRERERREZURGVmZmZmZhYRFVQRFDMiRVQVUVVVEQAAAAAAAAAAAAABFVUiUYiERVVURERVWIgzREREEQAAAAAAAAABE0REQzMzNEMzRE" +
        "QiJEREVRFEREQWEREREYhEZlREVVZmZmZmZVVERRVRIkRURFVVUVEAAAAAAAAAAAAAABVVVVVUVVVVVERERFiIcTZEREEQAAAAAAAAABETRERDMzNEREREMz" +
        "RERCJREURERRYREREYhEVmVERVVVVVZkVVVER3VURBRERmVVVREAAAAAAAAAAAAAABFVVVVUVVVVVEFERWiIFWZmFEEQAAAAAAAAABETNDREUzM0REREM0RB" +
        "ESJVVURFFWURERGIFVVVVENFVVVVVkQVVER3VTRERERlVVMxEAAAAAAAAAAAAAAAEVVVUlVVVVREREFmiIVGZhFEEQAAAAAAAAABETMzM0RVRERDNEMzQzNE" +
        "RVVVRFVlUREREREVVVVUQzNEVVVkRFVVV3czNFVUM0VTMxAAAAAAAAAAAAAAAAARVVVSVVVEVERBERGIREZhZFEAAAAAAAERERETREMzRFVERTNEQzMzRERV" +
        "VVRGZVMxERERERVVVVVDNEVVVmVURFaHFTNEVhMzVRMRAAAAAAAAAAAAAAAAARVVUiJVRFVVQREREYMzVRZhEAAAAAABdxERFEREM0RERmVURERDMzRERVVV" +
        "RWVVUxERERERFVVVZkREZlVmVEREiIVVVWZlEREREQAAAAAAAAAAAAAAAAARVVUXU0RFVVEQAAARMzUWZhEAAAAAAREYERREREMzRERGZVREQzMzNEVVVVVl" +
        "VVVVURERERVVdVZlRGZlVVVEREiEVVVVZREREREAAAAAAAAAAAAAAAAAARVVEREURVVREAAAARM0QWZhAAAAAAETRIhURFVDMzNERFVVREMxMzM1VVVWZmVV" +
        "VVVRERERFVd1VVRGYVVVVTRERDNVVVVREAAAAAAAAAAAAAAAAAAAAAAVdhGREURVUREAAAARFEVVURAAAAAAFEREYUREVTNEIkRFVVVEMzMzM1VVVVZmVVVV" +
        "UVUREWFVd3VVRBVVVURDNDMzMxFjURAAAAAAAAAAAAAAAAAAAAAAABERERERERUREAAAARZEVVEQAAAAABFEREZmZERVQzQjREVUREMzMzM0VVVVZlVVVmZm" +
        "UVURFVd3cRERVVZkREQ0VTMzEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEWFREAAAEWZVUREAAAAAABFVVVZmZEZmRDQzREVUREMzNDMzZlVVVVVVVmZmZW" +
        "FRVVZmYREXZlZVVYhVUzMzEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERVREAABZmVVURAAAAAAABVVZVZmZVZmREMzRERURDIjNEMzRERFVVVVVWZmZmZV" +
        "FVZmEXcRaFVVVVhlIzMzEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERUREAABZhFVURAAAAAAARVVZmZmVVZkRERDREREQzIkREQzMzREVVVVVVZmZmVFFV" +
        "ZmEXcRiIVVVBERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWFREAAAERFVURAAAAAAAVFVZmZmVWZUREREREREQyI0REREQzNEREVVVRVmZVRVFVZh" +
        "FxEViBFVVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWFREAAAABFVURAAAAAAEVVWZmZmZmZERERERERDMiRDREREMzRERDM1VFFERERFFmZoER" +
        "GBgREVVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERAAAAABFlYRAAAAAAEVVVZmZmZmZEREREREQzIkRDRERERENDREMzFEFERERDFnaIEYgV" +
        "ERERWBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAAABFmYRAAAAAAFmVVVmZmZmZEREREREQxIUREM0REREMzREQzRERERERBEXd4EYgRER" +
        "EXeBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFmYRAAAAABFmZVZmZmZmZUREQRFDQjExRDMzREREMRFDMzREREREIRERZniIgRAAAR" +
        "eRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFmERERAAABFmZmZmZmZmZFVEEREREREURBMxNERDRFUTMzRERURCIRERZmZmEQAAARcR" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFhERERERERZmZmZmZmZWVFVRERERERERQVFBRBFDNRQzM0REVUREERERVoZmEAAAARaBAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFBEREREREWZmZmZmZmZVZUQRAAAAAAAXFWQUQURBERQzNEREVUREEREVVRZmEAAAARVRAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARRBEREREREWZmZmZmZmZlVkQQAAAAAAABZhUWEREWZUQTNEREVUREEREVVxdxEAAAABURAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVVBEREWERFmZmd2ZmZmZVVTMQAAAAAAABZhdREREVERRDREREREREERERdxdxEAAAABFBAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARdVVhEREWZmZmZmdmZmZlVVUzEQAAAAAAABZhQREREUVURDREREREQXERERd3cRAAAAABFxAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEXeFURERFWZmZmZmZmZmVVVVUREQAAAAAAABFkQREREUVURUNEREREFhAAABFmYRAAAAABFhAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARGHiBERERFWZmZmZmZmZlVWVVERERERAAAAABEREQAAEUVUVURENEFEQRAAABFmERAAAAABFhAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERiIERERERVXZmZmZmZmZlZmZREREREREAAAABEVEQAAEURFVERTM0FBEQAAABFmERAAAAABEQAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAARFYgRERERERV3ZmZmZ2ZmZWZmVREREREREAAAABFVEQAAEURVVVVTM0VREAAAABZlERAAAAABEQAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAFVVVURAAAREVV2ZmZVZ2ZmVmZkVVERERVVEAAAAVUVEQAAFVVVVVVlVVVRAAAAABZmVREAAAAAEAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAABVVVREAAAARVVZmZVZlZ3ZlVVVEVRERERVVEAAAARVRERERVVVVVVVmZVURAAAAARFmZVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAVVVUQAAAAARVVZmZVZmZmZVVVVVURERVVVRAAAAARVREREVVVVVVVVVVmURAAAAFVFXd1UQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAVVVEQAAAAAVVXd3ZmVmZmZnZlVVUREVdVUQAAAAAXVRERFVFVVVVWZWVlURAAABVREXd1UQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAFVVVUQAAAAFVV3d2ZmVmZld3Z1VVERVXEREAAAAAAVUVERFVVVVVVVZmVlVREREVUREXdVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAFVUVUQAAAAFVd3ZlVWZWZVd3d1VVFVVVEAAAAAAAABFRVRFVZmVVVVZmZmVREVEVUREVVVEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAABVVFVEQAAARVXd3ZVVWVlVWZ3ZVVVVVd1EAAAAAAAAAEVVVVVZmVVVVVmZmVRVVVVERFVVREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAABVRUVUQAAFVVXd2ZVVVZVVmZmVVVVVVdVEAAAAAAAAAEVVVVVVVVVVVV2ZmZVVVURERFVVVEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAABVVEVURERVVVVdlVVVVVXd2VVVVVVVVVRAAAAAAAAAAEVVVVVVVVVVVVXZ3ZVZlVREVVVEVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAABVVUVVVUVVVVVVVVVVVV3d3VVVVVUVVURAAAAAAAAAAFVV2VWZVVVV3Zmd2ZmZmVVVVVUEVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAEUQURERERERERBFEFEd3RERERBFBRERBAAAAAAAAABRFd2ZWZkRVd3dmd2ZmZmVERERBREQREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "ABEURERERERERBRBFERERBREREERFHVBAAAAAAAAAAERRWZVZERnd3dmdER2V2V0dERBREEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AUREREREREREREREREREREERAAARZBAAAAAAAAAAAWURERREYWYRF3ZEQRFEFBVkRBRBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB" +
        "ERERERERERERERERERERAAAAAAEQAAAAAAAAAAABEAAAETQRERRWYRERERERFhEREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEAAAERVhAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=" },
      { w: 186, h: 138, fox: 98, foy: 128, dat:
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEQAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAR" +
        "ERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAEWZhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAERFhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAERFhEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREQAAERAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAERFhEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREREREREAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAEREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEzMRERZREQAAAAAAAAEQAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAEREYgREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERMzMxEWFmEQAAAAAAABER" +
        "AAAAAAAAAAAAAAAREAAAAAAAAAARERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREUMxVVERGGERAAAAAA" +
        "ABEREAAAAAEREQAAAAEREQAAAAAAAAERM3ERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERRBERFEQ1iIcRAA" +
        "AAAAABRBEQAAABEVYREAAAEVURAAAAAAABE1EREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFEREEREUNBiI" +
        "UREAAAAAABFEEQAAARVVVBEQAAETEREAAAAAARUxEREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABYRERERER" +
        "REiIFBEAAAAAABFVEQAAAVZVVEcREREWFxEQAAAAATEREREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERER" +
        "ERERRESERBEQAAAAERVRERERFVZoVVERERERQRERAAAAEUQREREREQABEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAR" +
        "EREREREYhERERBEQAAABERURERERRVZohVUREREReIgRAAAAETMREREREREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAREQAAAAERiERUQREQAAARMzURERERRFZndWZhERERFogREAAAEUFBERERERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAABEAAAAAERGFVUcREAAAATMzERERERRHZndmZhZhERFVFxEAAAERNERBERERiBERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAABEAAAAAERFVVVERAAAAATNDQRERERFXd1VmZmZmERFVVxEAAAERQURDM1VREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAABEAAAAAERFVVVERAAAAAURERBEREURVd3dWZmZmERREEREAAAERREETNEEREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAABEAAAAAERFVVVERAAAAARRERENRREVVV3d1YzZmUVRBEREAAAEREzMxERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAERERERAAABERFVVVERAAAAAREUFEVVFEVVV3d2UTNmFVVBERERERERVVEREREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAREREVERERERERiBRBYRAAAAARERNVVURFVVV3dlUzVVQRVVERERERERVVEREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAVVVVVERERETNYiBRGYRERERERERRVVVRRRFV3ZVVVVUREVVcRERERERVVERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAABFFVVRURBEVEzMRExNmZVERERERERFVZlF2FEVWiFVhZkQUVVEREREREVVUERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERYREVREVVVVREZmMzM2ZlVEEVERERFmZkF3URVViIZmFmRFVRERETMRFFVVQRAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERERRVVVVURCRmVmZmZWUTIxYRERFmZEZ3ZmFYiGZlFmFEVhERFRNVREVVQRAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERRhERERFVVVVUM0RFVmZmVlUzNEFxEWZhRBd3ZmZmaGZFVmREVmcRFBVVRVVUMREAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVmERERERFVVVVUQRRERVRBMzVTNVUWEWZnVEV4hmZ2ZnZkRFRFVVVRYRFVVVUzEREAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVWEREREREVU0RRERFEVVREMzM0VVVEaHM1REZ4d2dnZmZkRFZlUzURYUFVVEMxEREAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAXERERERERFVMzEREREUQ0RDMjMzVVVEF3czRERnd3d2ZmZmRFZlUzQREUFFREERERAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREAABERVVMxERERERMzMzMiMzVVVDN3cTNEEzF3d3ZmZmZVVVMUREFERFRBERERAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREAAAAAFVURMREREREXEzMzMyIzVVVCIRERIkQzNnF4ZmZmZmETM0QURERVMhER" +
        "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" +
        "AAEYgYGIgREAAAAAAAERERZmEREREREzNEQzM0REREMzIhMjNVZ3VEREQTQzGIRmZmZlVXZ4gTM1Zmd3ZhERMxEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAARGIERiBERERERAAAAAAEREXERERERMzEUMzREREREQyMzMzM2ZnRERmQ0QzIiEzZmZlVVeIEzMyFnd3URERVREAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAARGIGIgREREREREAAAAAEWZhERERFRNVRERVRERDNEIjMzMzMzZmRERGREM0MhM2d4Z2VViHREQzRHd1EREXVREAAAAAAAAAAAAREAAAAAAAAAAA" +
        "AAAAAAAAAAAAAWiBGBgRERESIREAAAAAFmERERERgYVVFURFZkRDRBIzMzMzMzWIVERFVEREQ0ZneId3d3hxRERERFVUEREREREQAAAAAAAAAAAREQAAAAAA" +
        "AAAAAAAAAAAAAAAAEXgREREREREiEREAAAAAERERERERiIFVVmVWZmREQSMyIzMzMzOFRURFVURENHZnd3d5dnYUREM0RFUUQRERExEQAAAAAAAAAAAREQAA" +
        "AAAAAAAAAAAAAAAAAAAAERERERERERMhEREREQAAERERERiIiBVVVmZmZURBQiMzIzMzIiEUVFVVVURER3dmd3eZUzETREQ0RFZmFhERFxEQAAAAAAAAAAAR" +
        "EQAAAAAAAAAAAAAAAAAAAAAAEREREREREURBEREREREREREREYgREUVVZWZVU0MxRBMzMzMzMjRBIiVctERU13dld3dkMzQTNENERGZmZhERFxEQAAAAAAAA" +
        "AAAREQAAAAAAAAAAAAAAAAAAAAAAF3ERERERRFQRERERMRERAAAAEYgREUVVZVVVMzMUEzMzMzM0VURERCRLtEVdzHVVURVTNEERMzRERGZmZhEXdxEQAAAB" +
        "ERAAAAEREQAAAAAAAAAAAAAAAAAAAAABFxERERFEREERERETERERAAAAERERFFVVVVVUMzMXEWEzMzNERVREREQRREiNPMVRIhUzRBEREzREQ2ZmZhEREREQ" +
        "ABEREREAABEREAAAAAAAAAAAAAAAAAAAAAARFxERERFERkQREREzMzERAAAAERERFVVVVVUzMzMxERMTMzRERVREREREFEiES8VSJVU0VmEREzREM1ZmZmER" +
        "EREREREVVVEREREREAAAAAAAAAAAAAAAAAAAAAF3dxEQEBRGZURXERExMzERAAAAERERFVVWZUMzNEQRERQTQzNERDM0RERMRE1ERMxmVVVWZmERE0RENFVm" +
        "ZmEREREREVVVVVUREREREAAAAAAAAAAAAAAAAAAAAAF3cRERERRmZEQXeIZlVVERAAAAERERRVVmZDNDREERERE0RDMzNDMzREQzRE3ERNxmaXd4ZhERETRE" +
        "RGZVZmVREREREWZVEREYh3cREAAAAAAAAAAAAAAAAAAAABZogREREURmZEMoiHZlERERAAAAERERM2ZmZEREREERERFBRERDM0QzRDM0RLzdvbFWmXeIZhER" +
        "ETRUREZlVVMxEREREWZVERERF3ERAAAAAAAAAAAAAAAAAAARERZogREREWZmZkI4iGZWZRERAAABERETMzNmY0RERBQRERFRREREM0QzQzNERMVM21VVV3mI" +
        "cREREUVEQzNVVTIhEREREWZmERERF3EQAAAAAAAAAAAAAAAAAAAREWZmYREREWZmZmIzQmZmYRERAQEREREzQzNmQ0REQUERERFVJERDMzNEMzRERWZERVVV" +
        "FpmGERERETFERDM1RDMxEREREWZmERERF3EQAAAAAAAAAAAAAAAAABFnEWZmEREREWZmaIUiI2ZhEREREREzM1ETQzZkNEQUQRERERFRIhQzM2REM0RERmZk" +
        "RmVVUVZhYREREUFERDNEQzMzEVERERFmYREREREQAAAAAAAAAAAAAAAAABF3dmZmEREREWZmWIEiJmZhERERERUzVVFEQzVkREREQREQAAFhZVExM2ZDM0QR" +
        "FmZmZmVVEVUVERERERQRRENEQzMzM1VREVVmdxEREREAAAAAAAAAAAAAAAAAARFohlVmERERFWZlWIgiJmYREREREVVVVVUUVVFVIiMRYWEQAAEUUWEUMWYz" +
        "MiIRFmZmZmVVFhURERAAARRUEzREQ0REEVVREVVmVREREREAAAAAAAAAAAAAAAAAARZohlVVERERFWVVGIiGZmYREREREURVVVRRERFVIjMRVBEQAAEVeBER" +
        "MRITMyI0QWZmZVURYREREQAAARVlETREQzRERFVVVWYRVUQREQAAAAAAAAAAAAAAAAAAARZ4hVVVERERRVVVWIiGZmERERETNEVVVVVVURFUMxYRRBEQAAER" +
        "MRERERIiMzM0REZmZTEhQREREQAAARZhERREMzNERFVVVmYRETNEEQAAAAAAAAAAAAAAAAAAARZ4hVRVERERRFVVWGiFYVEREREzNEZmZmZmVVVUQzQRRBEQ" +
        "AAFmQREREVEiMzMzRERmQRIiEREREAAAARZhERFEREFERFVmZmYRERFVEQAAAAAAAAAAAAAAAAAAABF4REZlQRUUVEREREVVVUEREREzNFZmZmZld3REQzMV" +
        "VxEAABFmYRERGZEyIzMzREREEzIhERERAAAAABERERFERERVRGZmZmEREREREQAAAAAAAAAAAAAAAAAAABcRRGZkRVVVQ0REFDM1VURBERVVRWZmZmZVd3RE" +
        "QzMVUREAABZocRERFVEzMzMzNDEzMzJYERERAAAAABERERFERESIRGZmZ3EREREREQAAAAAAAAAAAAAAAAAAABERRGZUVVUzMzNERDM2VUZlUWFVVVZmZmVV" +
        "d0RBRDOIcRAAARWIgREREXMzMzMzMzMzIjGIgRERAAAAABGBERQVRESIVURmZmERIzEREREREAAAAAAAAAAAAAAAABERETZkVVUzMzNGQzNGUUZmVWZmVmZm" +
        "ZmVXVVREREOIERAAARcYERERgRUTMzMzMzMzIjGIh1ERAAAAABEXERRFVERVZkRWZVRBETERERERERAAAAAAAAAAAAAAABERMzVmVVVVMzRmMzNlVWZlVWZm" +
        "ZmZmZlRVVVREQ0MVERAAARERERERF4iDMzMzMzQzMzMYhhFBAAAREREYEREURURVVWZlVVZmZmERERYREREAAAAAAAAAAAAAAAAREzVVEVVVMzR1U2ZmVmZU" +
        "RmZmZmZ3dVVVVURERDMxEAAAAAERERETERhRMzMzMzRDNDMUQUFRERERERGIEREXRERVVVZmZmZmZmYRFEUREREREAAAAAAAAAAAAAAREUREMzNVU1dVRGZm" +
        "ZmZERVVlZmR1VVVRVTNEREMxAAAAAAAAAAETRERDMzNEMzNERDIUREFRERFERBiBERERFERlREZWZmZmZmFhEVURF3d0QREAAAAAAAAAAAAREUQRMTNVVUdE" +
        "RERkZmZEVVVWZkRVVVVYiDNEREQRAAAAAAAAAAETRERDMzM0QzNERCIkRERVEURERBYRERERiERmVERVVmZmZmZlVUQRERZhEREREQAAAAAAAAARERERERVU" +
        "REREREREVEREVUVVVERFVVWIhxNkREQRAAAAAAAAAAERNEREMzM0REREQzNEREIlERRERFFhERERiERWZURFVVVVVmRVVUQRERZhERERERAAAAAAAAARERFl" +
        "UVVUREREMzRFRERFRERERERERVaIgVZmYUQRAAAAAAAAAAERM0NERTMzREREQzREERIlVVREUVZREREYgVVVVUQ0VVVVVWRBVUQRERZhERFVdxEAAAAAAAAR" +
        "FRVhFVM0REREQzRURERVNERERERERVaIhUZmEUQRAAAAAAAAAAERMzMzRFVEREM0QzNDM0RFVVVEVWVRERERERVVVVRDM0RVVWREVVVEERZmYREREREAAAAA" +
        "AAERVRERFlMxRERERERUREQzEzMzREREREEYhERmFkUQAAAAAAARERERNEQzNEVURFM0RDMzNERFVVVEZlUzERERERFVVVVUM0RVVWZVREVEEREWYREREREA" +
        "AAAAAAFVVVERFUMzNBREREQYGGaDgzRDQzNEVVERgzNVFmEQAAAAAAF3EREUREQzRERGZVREREMzNERFVVVFZVVTEREREREVVVVmRERmVWZUREQzERVWYRER" +
        "EREAAAAAAAEVVVWIhTMREREURBiIiIiIgzRERTMzURABEzNRZmEQAAAAABERgRFEREQzNEREZlVERDMzM0RVVVVWVVVVVRERERFVV1VmVEZmVVVUREREVRRF" +
        "URFmEREAAAAAAAEVVVVVUzEREREREViIiIiIhEM1VTREQQABEzRBZmEAAAAAARNEiFREVUMzM0REVVVEQzEzMzVVVVZmZVVVVVEREREVV3VVVEZhVVVVNEQi" +
        "VYREQRFmEREAAAAAAAERVVVVUxERERERERiIiIiIhEVVVEREUQABEURVVREAAAAAAURERhRERVM0QiREVVVUQzMzMzVVVVVmZVVVVRVRERYVV3dVVEFVVVRE" +
        "M0NEEYREQRERERAAAAAAAAERFVVVURERERERVVaIiIiIhFVVREREYQABFkRVURAAAAAAEURERmZkRFVDNCNERVREQzMzMzRVVVVmVVVWZmZRVREVV3dxERFV" +
        "VmRERDRVERVUQRERERAAAAAAAAABEVVVERERERERMzOIiIiIRFVUQUQRERERZlVREQAAAAAAEVVVVmZkRmZENDNERVREQzM0MzNmVVVVVVVWZmZlYVFVVmZh" +
        "ERdmVlVViFUzVYVWYRERERAAAAAAAAABEVVVERERERERMzOIiIiIRVVUREERERFmZVVREAAAAAAAFVVlVmZlVmZEQzNERFREMiM0QzNEREVVVVVVZmZmZlUV" +
        "VmYRdxFoVVVVWGUzVYVWYRERFRAAAAAAAAAAEVVREREREVZVRDOIiIiEVVVUREERERFmEVVREAAAAAABFVVmZmZVVmRERENERERDMiRERDMzNERVVVVVVmZm" +
        "ZUUVVmYRdxGIhVVUEREzVVVWYREVVRAAAAAAAAAAEXVWEREREVEVREGIiIhVVVRERBEQAAAREVVREAAAAAABUVVmZmZVZlRERERERERDIjRERERDM0RERVVV" +
        "FWZlVFUVVmEXERWIEVVVFFURIlVWYREVVREAAAAAAAAAERVWURERERZUREIlFEVVVUVVUREAAAAAEVVREAAAAAARVVZmZmZmZkREREREREMyJENEREQzNERE" +
        "MzVUUUREREUWZmgREYGBERVVFVVEIkVUQREWZBEAAAAAAAAAARERERERERFVVVIlVEVVVFVVURAAAAAAEWVhEAAAAAARVVVmZmZmZkRERERERDMiRENERERE" +
        "Q0NEQzMUQUREREMWdogRiBURERFYFnczREVURVEWZBEAAAAAAAAAABERERAAAREVVVVVVVVVRFVVERAAAAAAEWZhEAAAAAAWZVVWZmZmZkRERERERDEhREQz" +
        "REREQzNERDNEREREREERd3gRiBERERd4GBEzRERBFVVWZhEAAAAAAAAAAAEREQAAAAEVVVVVIiVVRFVRERAAAAAAEWZhEAAAAAEWZlVmZmZmZlRERBEUNCMT" +
        "FEMzNEREQxEUMzNEREREQhERFmeIiBEAABF5GFUzREREQRVWZhEAAAAAAAAAAAAAAAAAAAFVVVVVUiI0RVVRERAAAAAAEWYREREAAAEWZmZmZmZmZkVUQRER" +
        "ERERREEzE0RENEVRMzNERFREIhERFmZmYRAAABFxRFVVRFRGZVVVVhEAAAAAAAAAAAAAAAAAAAEVVVVVJ3UURRVVERAAAAAAEWERERERERFmZmZmZmZlZUVV" +
        "ERERERERFBUUFEEUM1FDMzRERVREQRERFWhmYQAAABFoEzNVVVRGZVVVVhEAAAAAAAAAAAAAAAAAAAEREVVVEREUEWEVERAAAAAAEUERERERERZmZmZmZmZl" +
        "VlRBEAAAAAABcVZBRBREERFDM0RERVREQRERVVFmYQAAABFVFTNVVWETNVVVUREAAAAAAAAAAAAAAAAAAAAREVVRERERERVRERAAAAABFEERERERERZmZmZm" +
        "ZmZmVWRBAAAAAAAAFmFRYRERZlRBM0RERVREQRERVXF3EQAAAAFRVTMRVWVTNVMxERAAAAAAAAAAAAAAAAAAAAABEVVRkRERERVVERAAAAERVUERERYREWZm" +
        "Z3ZmZmZlVVMxAAAAAAAAFmF1ERERURFENEREREREQRERF3F3EQAAAAEUEjMzZlERFVMxEAAAAAAAAAAAAAAAAAAAAAABEVYREQAAEWEVERAAAAF1VWERERZm" +
        "ZmZmZ2ZmZmVVVTMRAAAAAAAAFmFBERERRVRENERERERBcRERF3dxEAAAAAEXETMzEVERERMxEAAAAAAAAAAAAAAAAAAAAAABVXEQAAAAEWEREQAAABd4VRER" +
        "EVZmZmZmZmZmZVVVVREQAAAAAAAAEWRBERERRVRFQ0REREQWEAAAEWZhEAAAAAEWEREzEREREREREAAAAAAAAAAAAAAAAAAAAAABEREQAAAAEREREAAAABeI" +
        "EREREVZmZmZmZmZmVVZVUREAABEAAAAAERERAAARRVRVREQ0QURBEAAAEWYREAAAAAEWEREREREREREREAAAAAAAAAAAAAAAAAAAAAAAEQAAAAAAEREREAAA" +
        "ABgRERERFVdmZmZmZmZmVmZlEREAAREQAAAAERURAAARREVURFMzQUERAAAAEWYREAAAAAEREREREAAAABERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAERERERFXdmZmZnZmZlZmZVEREAAREQAAAAEVUQAAARRFVVVVMzRVEQAAAAFmUREAAAAAERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAEAAAERVXZmZlVnZmZWZmRVUREQFVUQAAABVRURAAAVVVVVVWVVVVEAAAAAFmZVEQAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAEAAAAAFVVmZlVmVndmVVVURVERERFVUQAAABFVEQAAFVVVVVVWZlVREAAAABEWZlVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAEAAAAAFVVmZlVmZmZlVVVVVRERFVVVEAAAABFVERERVVVVVVVVVWZREAAAAVUVd3VRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAARgQAAABVVd3dmZWZmZmdmVVVRERV1VRAAAAABdVEREVUVVVVVZlZWVREAAAFVERd3VRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAERgQAAAVVXd3ZmZWZmV3dnVVURFVcREQAAAAABVRUREVVVVVVVVmZWVVERERVRERd1VRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAABGIEAAAAVV3dmVVZlZlV3d3VVUVVVUQAAAAAAAAEVFVEVVmZVVVVmZmZVERURVRERVVURAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAARiIEAABFVd3dlVVZWVVZndlVVVVV3UQAAAAAAAAARVVVVVmZVVVVWZmZVFVVVUREVVVERAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVEREVVVd3ZlVVVlVWZmZVVVVVV1UQAAAAAAAAARVVVVVVVVVVVXZmZlVVVREREVVVURAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFVERERFVVVV2VVVVVVd3ZVVVVVVVVVEAAAAAAAAAARVVVVVVVVVVVVdndlVmVVERVVURVRAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVEQABVVVVVVVVVVVXd3dVVVVVRVVREAAAAAAAAAAVVXZVZlVVVXdmZ3ZmZmZVVVVVQRVRAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEVVREAABREREREEUQUR3dEREREEUFEREEAAAAAAAAAFEV3ZlZmRFV3d2Z3ZmZmZUREREFERBEQAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVUREAABREREREFEEUREREFEREQREUdUEAAAAAAAAAARFFZlVkRGd3d2Z0RHZXZXR0REFEQQAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVVREAABREREREREREREREREQREAABFkEAAAAAAAAAABZRERFERhZhEXdkRBEUQUFWREFE" +
        "EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVVREAAAEREREREREREREREREAAAAAARAAAAAAAAAAAAEQAAARNBERFFZhEREREREW" +
        "ERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVRUREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAARFWEAAA" +
        "AAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVVVVREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAR" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVERVRVVQQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVRVRVVREQQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVERVEREQQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVVRREREEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVURBREEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERERQREQAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" },
      { w: 198, h: 134, fox: 106, foy: 130, dat:
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "ABYREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAABYREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAARYREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARZhEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWZhEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERZhEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERZhERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERgREAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEYEREAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "ERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERAAABEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAREREQAAABEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERERERAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAABEREREAAAARERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEREREzMxEREWUREAAAAA" +
        "AAABEAAAAAAAAAAAAAAAAAAAAAAAAAAAARFxEREQAAERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERFEMzMz" +
        "ERFhZhEAAAAAAAAREQAAAAAAAAAAAAAAERAAAAAAAAAAETEREREAABEREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAEWZEQRMxFVVRERhhEQAAAAAAARERAAAAABEREAAAABEREAAAAAAAABFREREREREREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAERERREEREURENYiHEQAAAAAAAUQREAAAARFWERAAABFVEQAAAAAAARMREREREREYERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAERERERERERRDQYiFERAAAAAAARRBEAAAEVVVQREAABExERAAAAAAEVMRERERERGRERAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREREREREURIiBQRAAAAAAARVREAAAFWVVRHERERFhcREAAAAAExEREREREWEREQAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREQAAAREUREhEQREAAAABEVURERERVWaFVREREREUEREQAAABFEERERERVREREAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARAAAAAAARGIREREQREAAAAREVEREREUVWaIVVEREREXiIEQAAABEzEREU" +
        "M0QRERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERERAAAAAAAREYhEVEERAAAAETM1EREREURWZ3VmYRERERaI" +
        "ERAAABFBREQ0EUEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERERERAAAAAAARERhVVHEQAAAAEzMxEREREUR2" +
        "Z3ZmYWYRERVRcRAAAAETREExERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERFVVREREQAAAAARERVVVREQAAAA" +
        "EzQ0ERERERV3dVZmZmZhERVVcRAAAAEUFBUREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERERFkRVVVVVERAAAAAR" +
        "ERVVVREQAAAAFEREQRERFEVXd3VmZmZhEURBERAAAAEUQzEREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVWRmERER" +
        "VUVVERAAAAARERVVVREQAAAAEURERDUURFVVd3dWM2ZlFUQRERAAAAERNRERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAXVWEREREREUREQRAAAAERERVVVREQAAAAERFBRFVRRFVVd3dlEzZhVVQREREREREVVRERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAEREREREREREUVEQREAABEREYgUQWEQAAAAERETVVVERVVVd3ZVM1VUEVVREREREREVVRERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAERERERAAABERVVVRERERMzWIgURmEREREREREUVVVUUURVd2VVVVVERFVXEREREREVVBERAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREAAAAAABERVVVVVVETMzERMTZmVRERERERERVWZRdhRFVohVYWZEFFVRERERERFVVVQRAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERVVVVVVRERmZjMzNmZVRBFRERERZmZBd1EVVYiGZhZkRVUREREzERRVVVQR" +
        "EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEREVVVVUREJEZlZmZmVlEyMWERERZmRGd2ZhWIhmZRZhRFYR" +
        "ERUTVURFVUMREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVUVVTNEVUQzRERVZmZlZVMzRBcRFmYUQXd2Zm" +
        "ZmhmRVZkRFZnERQVVUVVVRMREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEVVVVTMzRUQRREREVUQTM1UzVV" +
        "FhFmZ1RFeIZmdmZ2ZERURVVVUWERVVVVMxEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARFVVFETMREREREU" +
        "RVVURDMzNFVVRGhzNURGeHdnZ2ZmZERWZVM1EWFBVVRDMREREREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERRE" +
        "RERBERERERERRENEQzIzM1VVRBd3M0REZ3d3dmZmZkRWZVM0ERFBRURBERERERERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAABERFUEREREREREREREzMzMzIjM1VVQzd3EzRBMxd3d2ZmZmVVVTFERBRERUQREQAAERVVUREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "ERAAAAAAAAAAAAAAAAABEREREREREAAAERERcRMzMzMiM1VVQiERESJEMzZxeGZmZmZhEzNEFEREVTIRAAAAEVEVEVEQAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAABERERAAAAAAAAAAAAABERERERERERAAAAEREYhmEzETMzNFZUQiISIiIkQRERGIZmZmYREyNERERFVRMRAAAAERVRFRERAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAABERiIgRERAAAAAAAAAAAREYERERERERAAAAEYiIiIcRhTMzFEZlRBIjIiIURBRVYRZmZlZhETRERERVREERAAAAEVVRcXYREAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREYiIiBEREAAAAAAAAAARGIERERERERAAAAERGIiIhhiDMzRERVVVIjMiNERBPx9hVWZW9hMTM0REREREERAAAA" +
        "ERWBEYEREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARiIgRiIiBEQAAAAAAAAARERERERERERAAAAEYgRdxYWERIRNEFDVVUxMzNEREFTH0FWVVYRQTE0" +
        "RFVEFEgREAABEzOIGIiBEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFoiIERGIiBEQAAAAAAAAAAERERERVVEREAAAGBF1ZmZmZiIzEzQzNVUzMzExRGYR" +
        "RRFmYREUMzM0NFVERWFhERERREMUGIEREQAAAAAAAAAAAAEQAAAAAAAAAAAAAAAAAAAAF4iBEYiIiBEQAAAAAAAAAAERFRERVVVhERERGIhXZmZmZlVTMzMT" +
        "M0M0QzMRRmZVEXd39ndVMjMzM1VBRBFFERREREE0aIEREQAAAAAAAAAAABERAAAAAAAAAAAAAAAAAAAAEYgREYiIEREQAAAAAAAAAAEURTVRERUWYRERGIVX" +
        "d2ZmVmVTEyIzM0M0EREhEWZVZ3d3d3d1IjMzIlVBFEQTM0RERBQREYgREQAAAAAAAAAAABERAAAAAAAAAAAAAAAAAAAAERERERgREREQAAAAAAAAAAFVVRER" +
        "ERRERBERZVVVVVVVVmZmMyIzNmZmZhEiRBEWZ3d3d2YRMzIjIjNBVUUzNWREEUERERgREQAAAAAAAAAAARERAAAAAAAAAAAAAAAAAAARdxEREREREREREREA" +
        "AAAAARJRERERERZERERGZmVWZlVWVmZmZTIjRVZmZmIRFEEVZ352dmQzMyIiIjQRVVVVZmEVZhERERGBERAAAAAAAAAAARERAAAAAAAAAAAAAAAAAAARcREA" +
        "ABEREREREREQAAAAERVRERERFEYUQzRBdmZmZmVWZmZVZVQjFVVmVmEjFUEeVWZmblMzMiNEIkRERVVWZkiIERERERERERAAAAAAAAAAARERAAAAAAAAAAAA" +
        "AAAAAAEXcREAABERERERESERAAAAERURERERZhFlUzEXdmZmZmZWZmVVVVRBFVVlVmIzFVERHkFeUzERNERERERERFVWYUSBEREAAAEREQAAAAAAAAAAAREQ" +
        "AAAAAAAAAAAAAAERERd3cRAAABERERESIhERAAAAEREREREVVVYRVXd3d3ZmZmZmZmVVVVVERRVERmEjFVUxFBESEzMRZkREVVVURVVERERBEREAAAAAAAAA" +
        "AAAAAAAAEREQAAAAAAAAAAAAABEREWd4ERAAABEREUQyIhERAAAAABERERFUEREREXd3ZmZmZmZmZohVVVVEZlM0RjMyFVUzESIiITMWZjREVVVURBREVENE" +
        "EREAAAAAAAAAAAAAAAABEREQAAAAAAAAAAAAABZxEWiIERAAABEUREVEQRERAAAAABEREWZhEREREWZ2REVVaIZnaIhlVVZVZmUzFEMyIRVTMiIiISMTEiRE" +
        "RWZERERFVVMzMREAAAAAAAAAAAAAAAABEREAAAAAAAAAAAAAARdxFmiGERAAARRERERBERERAAAAABERFmYRERERFmZlRFVViGZmVoiIM1ZmVmZmRBRCIiNV" +
        "YxIiIiIzMiFVVEZkRVRVVVMzExERAAAAAAAAAAAAAAAREREAAAAAAAAAAAAAAWaHZmZhERAAARREZmQREREREREQABERYXcREAABEWZlM0VVVVVWVVZjM0Vm" +
        "RGZkRERDMjMRZkERES4zMjZlUWZVVVVWiBEzMzQREAAAAAAAAAAAAAARERAAAAAAAAAAAAAAAWaIZmZhEREREURGZVRBEREREREREREWZmERAAABEVVmMzVV" +
        "VVVmZVMhMzVmVGZlRVQxMzMRHmVeUUEjM0ZlVXdVVVVmhhMzMzMREAAAAAAAAAAAEREXERAAAAAAAAAAAAAAABZ4hlZhEREREWZmZERFUREREzMRERERERER" +
        "EAABEVVVVVZVZmZmQyIjIxJmVWZVVVVDMzMzFWZmVUIiE2ZlVXdhNVZmZlURMzMREAAAAAAAAREREXdxEQAAAAAAAAAAAAAAABF4hVVhEREREWZmZERBF4ER" +
        "MzERERERERERAAABFVFVVVZmZmZDMzMzMiIUVWZVVVVEMTMzNmZmZVEmZmZmZnZhVWZmdmYREVVEERAAAAABERERGIdxEQAAAAAAAAAAAAAAABd4hVVRERER" +
        "EWZmZmQyJ4iFMzMRERERERERERERURMzNVZmZDMzMzMzMyEiImZVdVRERBMzMWiGZhZmZlZmZ4YRVWd2d2YREXUzERAAAAAREVVREYdxEQAAAAAAAAAAAAAA" +
        "ABERREVVERERFmZmZmQiKIh2ZhMxERAAAAAREREYERMxFERDMzNERERDMyITIzVWd1REREE0MxiEZmZmZVV2eIEzNWZnd2EREREVERAAABEVVVERERcREAAA" +
        "AAAAAAAAAAAAABERRGVRERERFWZmZoYiOIhmZlUzERAAAAARGIiIiIVUQUMzNEREREREMjMzMzNmZ0REZkNEMyIhM2ZmZVVXiBMzMhZ3d1ERERMxERAAARFV" +
        "UREREREREAAAAAAAAAAAAAAAAAERRmZUERERRWZlVYhVNCJmVVFVERAAAAARGBEYiIFRFERFVEREQzRCIzMzMzM2ZkRERkRDNDITNneGdlVYh0REM0R3dRER" +
        "ERFxERAAEVVVERERERERAAAAAAAAAAAAAAAAAAARFmZERVERRVVVVYgRIjNmZmURERAAAAARERERERVVVUREVmZEQ0QSMzMzMzM1iFRERVRERENGZ3iHd3d4" +
        "cURERERVVBEREXdxERAAFVVVEREREREQAAAAAAAAAAAAAAAAAAARM2VFVVVUVFVVEYiIImZmZmERERAAAAARERERFEVVVmVVZmZkREEjMiMzMzMzhUVERVVE" +
        "RDR2Z3d3eXZ2FERDNERVFEYRERdxERERFlVVEREREREAAAAAAAAAAAAAAAAAAAARM1ZFVVM1RERVVYiIImZmZhEREQAAAAARERERREVWZmZmZmVEQUIjMyMz" +
        "MyIhFFRVVVVEREd3Znd3mVMxE0RENERWZhYRERERERERFmZlEREREREAAAAAAAAAAAAAEREAAAARE1ZlVVMzMzRERYiIZmZmERERAAAAAAARERERVVVVZWZl" +
        "VVNDMUQTMzMzMzI0QSIlXLREVNd3ZXd3ZDM0EzRDRERmZmYREREREAABZmZmZhERUREAAAAAAAAAABEREREQAAARFEVRFVVTMzNEREZoZmZmEREAAAAAAAAR" +
        "ERERVVVVVVVVUzMzFBMzMzMzNFVEREQkS7RFXcx1VVEVUzRBETM0RERmZmYREREREAABFmZmZ3ERUREAAAEREQAAARERV2EQAAARFERDM1VVMzNEQURFVmFR" +
        "EREAAAABEREREREUVVVVVVVVRDMzFxFhMzMzREVUREREEURIjTzFUSIVM0QRERM0RENmZmZhEREREAABERZmZUQUERAAABERERAAARRFEWEQAAAREREREzVV" +
        "MzRGZEMzVVVBEREAABERETEREREzM1ZmZVVTMzMzMRETEzM0REVURERERBRIhEvFUiVVNFZhERM0RDNWZmZhEREREAABEVVhFTM1ERAAABFRVxERERRBEREQ" +
        "AAERURERETVVUzRmZDMzVVVBEREREREVVTMzETMzM2ZmZUQzMzREEREUE0MzREQzNERETERNRETMZlVVVmZhERNERDRVZmZmUREREREREVURERERERAAABEX" +
        "FhEREREREREQAAFVUVZRFVVVVVd1UzM0ZVVEQRERERMURVNVURE0MzZmZDM0M0RBERERNEQzMzQzM0REM0RNxETcZml3eGYRERE0RERmVWVVMRERERERZmER" +
        "ERERERAAABERVmYRERFhEREAAAFVURYRVVVUREdVVTM2ZVFGZREREzNERFVVVUREMzZmZERERERBERERQUREQzNEM0QzNES83b2xVpl3iGYRERE0VERGZVUz" +
        "IhEVVREVVmERERERERERERERFmZhEREWEREAAAFVVRERZTM0REREREZmVVVmZlERUzNERVVVVEFEM2ZmQ0REREQUERERUURERDNEM0MzRETFTNtVVVd5iHER" +
        "ERFFREMzVVRDMjFFVVUWZmERAAABERERERERFmZmEREWYREAAAEVVVERVDM0REREREZmZVZmZVVWFVRFVmVVVVUVVVZEM0REREFBERERVSREQzMzRDM0REVm" +
        "REVVVRaZhhERERExREQzNUMzMzNFVVVmZhERAAABERFEQRERERZmERERQREAAAAVVViIUzMxRERERERGZmZlVFVWZVVWZmZmVmVRERVERERBREEREAABUSIU" +
        "MzNkRDNEREZmZEZlVVFWYWERERFBREQzREMzMzFFVVZ3ZhERAAABEVFEQRERFVZVURERUREAAAARVVVVMzMTREREQzNERmZkREZmZmVVVmZmZmZlURVVJERE" +
        "REEREAABYWVRMTNmQzNEERZmZmZlVRFVFREQAAEUEURDREM0RERFZmZ3dmERAAABEVVERBERFERFURERVREAAAABFVVVMRERERRERDNERVREREVWZmZmZmZm" +
        "ZmZVVRVVIiIxEWFhEAABFFFhFDFmMzIiERZmZmZlVRYVEREAAAEUVBM0REMzRERFZmZmZkQREAABERFVNFERhEREQRERVREQAAABFVVVERERERFERERFVURE" +
        "RFVVVmZmZmZmZVVXd1VUMiMxEVQREAABFXgRETESEzMiNEFmZmVVEWEREREAAAEVZRE0REQzNERGZmZmVmRBERERERFFM1UYiEREEREVVVEQAAABFVURERER" +
        "ERERRERFRERERVVVVVZmZmZmZVVXd0REQzFhEUQREAABETERERESIjMzNERGZmUxIUERERAAAAEWYREURDNEFERmZmZmVWVRERERGIFERFWIEVVkEREVRFEQ" +
        "AAABFVURERERERERFBFBREREVUREVmZmZnZmZVV3dEREQzNBEUQRAAABZkERERFRIjMzM0REZkESIhEREAAAAAAWYRERRERERVRERVVVVVVRERERGIFEIkGB" +
        "VVVmERF2ZBEQAAAAF1EREREREREREVWIiBhmMzNERVVkRHd1VVVVVUREQzMxFVcRAAARZmERERmRMiMzM0RERBMyIREREAAAAAARERERRERESFVERVVVVVUR" +
        "EREYgXEUJFGIVVZmYRFmZhEQAAAAAVYRERERERERERGIiIiIgxE0RERERFVVVVVVVERBQzMxFVEQAAAWaHERERVRMzMzMzQxMzMyWBEREAAAAAARERERRERE" +
        "SIZUREVVVVVREREVVmERNVVoVVZmURFmZhEQAAAAARZVERERERERFVWIiIiIiIgzNEREREVVVVVERDM0REM4iHEQAAEViIERERFzMzMzMzMzMyIxiIEREAAA" +
        "AAARgREUFURERWZlRFVVVWZhERFhFhFxM1VVVVVGVRVmZmEQAAAAABEREREREVYREzNoiIiIiIgzQzREREVVVVRFVTRDNEQ4iBEQAAEXGBEREYEVEzMzMzMz" +
        "MyIxiIdREQAAAAARFxEURVVERWZlRFVVVWZhERFmVlFxEzVFVVVEVVVVZmEAAAAAAAEREREREVFVUzM4iIiIiIhDQzRERERFVVREVVVURENDFREQAAARERER" +
        "EReIgzMzMzM0MzMzGIYRQQAAERERGBERFEVEVVVmZVVWZmZhEREWRkERQzIkVVQVUVVVERAAAAAAAAAAAAABERYRVDM4iIiIiIhEM0QzNERFVVVVVVVEREQz" +
        "MRAAAAABERERExEYUTMzMzM0QzQzFEFBURERERERiBERF0REVVVWZmZmZmZmERRFREUVUSJEVURFVVUVERAAAAAAAAAAAAAAERFVREQ4iIiIiIhEVVVTM0RB" +
        "EREVUVUzRERDMQAAAAAAAAABE0REQzMzRDMzREQyFERBURERREQYgRERERREZURGVmZmZmZhYRFVREd1VEQURERmVVVREQAAAAAAAAAAAAAAABFVVEQYiIiI" +
        "iERFVVVTMzVRAAAVWIgzREREEQAAAAAAAAABE0REQzMzNEMzREQiJEREVRFEREQWEREREYhEZlREVVZmZmZmZVVEREd1U0RERERlVVMxEQAAAAAAAAAAAAAA" +
        "AAERVVUiiIiIhERVVVREREVRAAAViIcTZEREEQAAAAAAAAABETRERDMzNEREREMzRERCJREURERRYREREYhEVmVERVVVVVZkVVVERFd3MzRVVUM0VTMxEQAA" +
        "AAAAAAAAAAAAAAERVVUiVRRVVVVVVURERERBAAAWiIFWZmFEEQAAAAAAAAABETNDREUzM0REREM0RBESJVVURFFWURERGIFVVVVENFVVVVVkQVVEVWhxUzRF" +
        "ZhMzVRMREAAAAAAAAAAAAAAAAAFVVVVVVVRVVVVVVUQUREVRAAAWiIVGZhFEEQAAAAAAAAABETMzM0RVRERDNEMzQzNERVVVRFVlUREREREVVVVUQzNEVVVk" +
        "RFVVZoiFVVVmZlEREREREAAAAAAAAAAAAAAAAAERVVVVVVVVVVVVRERERBZhAAABGIREZhZFEAAAAAAAERERETREMzRFVERTNEQzMzRERVVVRGZVMxERERER" +
        "VVVVVDNEVVVmVURFZohFVVVWVRERERERAAAAAAAAAAAAAAAAAAERFVVVVSJVVVVEVUREQREQAAAAEYMzVRZhEAAAAAABdxERFEREM0RERmVURERDMzRERVVV" +
        "RWVVUxERERERFVVVZkREZlVmVEREREQzVVVVVREREREQAAAAAAAAAAAAAAAAAAAREVVVVVIiVURFVVVBEREQAAAAARMzUWZhEAAAAAAREYERREREMzRERGZV" +
        "REQzMzNEVVVVVlVVVVURERERVVdVZlRGZlVVVEREMzMzMRY1EREQAAAAAAAAAAAAAAAAAAAAAAAAEVVVVSdVNERFVVUREREQAAAAARM0QWZhAAAAAAETRIhU" +
        "RFVDMzNERFVVREMxMzM1VVVWZmVVVVVRERERFVd1VVRGYVVVVTRERFUzMxEREREAAAAAAAAAAAAAAAAAAAAAAAAAEVVVVRERFERVVVEREAAAAAAAARFEVVUR" +
        "AAAAAAFEREYUREVTNEIkRFVVVEMzMzM1VVVVZmVVVVUVUREWFVd3VVRBVVVURDNDRFMzMxEREAAAAAAAAAAAAAAAAAAAAAAAAAAAEVVVERERFERVVRERAAAA" +
        "AAAAARZEVVEQAAAAABFEREZmZERVQzQjREVUREMzMzM0VVVVZlVVVmZmUVURFVd3cRERVVZkREQ0MyMzMxEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFXdhEZER" +
        "ERERVRERAAAAAAAAEWZVUREAAAAAABFVVVZmZEZmRDQzREVUREMzNDMzZlVVVVVVVmZmZWFRVVZmYREXZlZVVYhVMxEREREAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAEREREREREREWEVERAAAAAAABZmVVURAAAAAAABVVZVZmZVZmREMzRERURDIjNEMzRERFVVVVVWZmZmZVFVZmEXcRaFVVVVhlMxERERAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAARERERERERERVVERAAAAAAABZhFVURAAAAAAARVVZmZmVVZkRERDREREQzIkREQzMzREVVVVVVZmZmVFFVZmEXcRiIVVVBEREQAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERVRERAAAAAAAAERFVURAAAAAAAVFVZmZmVWZUREREREREQyI0REREQzNEREVVVRVmZVRVFVZhFxEViBFV" +
        "VRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEWEVERAAAAAAAAABFVURAAAAAAEVVWZmZmZmZERERERERDMiRDREREMzRERDM1VFFERERF" +
        "FmZoERGBgREVVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEWEVERAAAAAAAAABFlYRAAAAAAEVVVZmZmZmZEREREREQzIkRDREREREND" +
        "REMzFEFERERDFnaIEYgVERERWBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERERERAAAAAAAAABFmYRAAAAAAFmVVVmZmZmZEREREREQx" +
        "IUREM0REREMzREQzRERERERBEXd4EYgREREXeBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREQAAAAAAAAABFmYRAAAAABFmZVZmZm" +
        "ZmZUREQRFDQjExRDMzREREMRFDMzREREREIRERZniIgRAAAReRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERAAAAAAAAAAABFmERER" +
        "AAABFmZmZmZmZmZFVEEREREREURBMxNERDRFUTMzRERURCIRERZmZmEQAAARcRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAABFhERERERERZmZmZmZmZWVFVRERERERERQVFBRBFDNRQzM0REVUREERERVoZmEAAAARaBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAABFBEREREREWZmZmZmZmZVZUQRAAAAAAAXFWQUQURBERQzNEREVUREEREVVRZmEAAAARVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAARRBEREREREWZmZmZmZmZlVkQQAAAAAAABZhUWEREWZUQTNEREVUREEREVVxdxEAAAABURAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVVBEREWERFmZmd2ZmZmZVVTMQAAAAAAABZhdREREVERRDREREREREERERdxdxEAAAABFBAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABdVVhEREWZmZmZmdmZmZlVVUzEQAAAAAAABZhQREREUVURDREREREQXERERd3cRAAAAAB" +
        "FxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAXeFURERFWZmZmZmZmZmVVVVUREAAAAAAAABFkQREREUVURUNEREREFhAA" +
        "ABFmYRAAAAABFhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEQAAAXiBERERFWZmZmZmZmZlVWVVERAAARAAAAABEREQAAEUVU" +
        "VURENEFEQRAAABFmERAAAAABFhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERiBAAAYERERERVXZmZmZmZmZlZmZRERAAEREAAA" +
        "ABEVEQAAEURFVERTM0FBEQAAABFmERAAAAABEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREYiBAAABERERERV3ZmZmZ2ZmZWZm" +
        "VRERAAEREAAAABFVEAAAEURVVVVTM0VREAAAABZlERAAAAABEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVWIEQAAABAAABEVV2" +
        "ZmZVZ2ZmVmZkVVEREBVVEAAAAVUVEQAAFVVVVVVlVVVRAAAAABZmVREAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEVVVVVEQ" +
        "AAAAAAABVVZmZVZlZ3ZlVVVEVRERERVVEAAAARVREAABVVVVVVVmZVURAAAAARFmZVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAABVVVVUREQAAAAAAABVVZmZVZmZmZVVVVVURERVVVRAAAAARVREREVVVVVVVVVVmURAAAAFVFXd1UQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAVVVVREREAAAAAAAAVVXd3ZmVmZmZnZlVVUREVdVUQAAAAAXVRERFVFVVVVWZWVlURAAABVREXd1UQAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAVVVUREAAAAAAAAAFVV3d2ZmVmZld3Z1VVERVXEREAAAAAAVUVERFVVVVVVVZmVlVREREVUREXdVUQAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFVVVVREAAAAAAAAAFVd3ZlVWZWZVd3d1VVFVVVEAAAAAAAABFRVRFVZmVVVVZmZmVREVEVUREVVVEQAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFVVRVREAAAAAAAARVXd3ZVVWVlVWZ3ZVVVVVd1EAAAAAAAAAEVVVVVZmVVVVVmZmVRVVVV" +
        "ERFVVREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVEVUREAAAAAAAFVVXd2ZVVVZVVmZmVVVVVVdVEAAAAAAAAAEVVVVVVVVV" +
        "VVV2ZmZVVVURERFVVVEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVRVRVREAAAAAABVVVVdlVVVVVXd2VVVVVVVVVRAAAAAAAA" +
        "AAEVVVVVVVVVVVVXZ3ZVZlVREVVVEVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVERVREREAAAAVVVVVVVVVVVV3d3VVVVVU" +
        "VVURAAAAAAAAAAFVV2VWZVVVV3Zmd2ZmZmVVVVVUEVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVVRVVVVEQAAAURERERBFE" +
        "FEd3RERERBFBRERBAAAAAAAAABRFd2ZWZkRVd3dmd2ZmZmVERERBREQREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREURBRERERB" +
        "AAAURERERBRBFERERBREREERFHVBAAAAAAAAAAERRWZVZERnd3dmdER2V2V0dERBREEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "ABERERRERERBAAAUREREREREREREREREERAAARZBAAAAAAAAAAAWURERREYWYRF3ZEQRFEFBVkRBRBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAABERRERERBAAABERERERERERERERERAAAAAAEQAAAAAAAAAAABEAAAETQRERRWYRERERERFhEREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAABEREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEAAAERVhAAAAAAAQAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" },
      { w: 181, h: 133, fox: 88, foy: 129, dat:
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFhEAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAWEQAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARYRAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFmEAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFmYRAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARZhEAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFmEQAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREQAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERAAAREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARgRAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERERERFlERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARgRAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABMzMRERERZhEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERMzMzERFhiGERAAAAAAAAAAABEAAAAAAAAAAAAAAAAAAAAAAAARERAAAAARAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERQzEVVRERGIhxEAAAAAAAAAARERAAAAAAAAAAAAAAAAAAAAAAEREREAAAAREQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARREQTERFERDWIiFERAAAAAAAAABEREAAAAAAAAAAAAAAAAAAAAAARcREAAAAREQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARYRREERERQ0QYiIUREAAAAAAAABFEERAAAAAAAAAAAAAAAAAAAAATERERAAAREQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEREREREREUREiIEUEQAAAAAAAAEURBEAAAAAERAAAAARAAAAAAAVERERAAAREQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERERERERRERIREQREAAAAAARERVREQAAAAEVUQAAAREQAAAAARERERERERgRAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAERiEREREQREQAAAAEREVVRERAAABFVURERERURAAAAARURERERERkRAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREYhEVUQRERAAAAETMxURERERERFlVVEREREREQAAABMREREREWERAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERGFVVRxEQAAAAATMzNRERERERFWZVVxERFhcRAAABFEERERFVERAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEQAAAAAAAAEREVVVVREQAAAAATM0QRERERERRFaIVVERERQREQAAETQREUNEEQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERFREREAAAAAARERVVVRERAAAAABREREERERERFEZndmYRERGIgRAAARRERDQUEQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERZFVREREQAAABERVVVVEREAAAAAEURERBEREREVVmdmZmEREWiBERERERRBMREQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVZGERFVVVERAAABERFVVVUREQAAAAARERREQ1ERFEVXVWZmZhERVREREREURBUREQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAXVhERERVFUREAAAERGIFEQWERAAAAAREREURFVVREVVd3ZmZmYRFREREREREzMREAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREQAAEUREERERETWIgURGYREQAAERERETVVVUREVVV3dWM2ZRVBERERERFVUREQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAAARRURREREzMRExNmZlURERERERERRVVVVEVVVXd2UzZhVUEREREREVVREQAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVVVVVEzM2YzMzZmZVRBFVEREREVVmVUVEVVd2UzVVQVVRERERERVVERAAAAAAAAAAAA" +
        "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" +
        "VmZ3dmERF1MRAAAAABEVVRGIdxEAAAAAAAAAAAAAAAAAABEzZURVEUVVVYgSImZVFREAAAARiIiIVUFDM0REREREMjMzMzNmZ0REZkNEMyIhM2ZmZVVXiBMz" +
        "MhZ3d1ERERFRAAAAARFVURERh3EAAAAAAAAAAAAAAAAAAAETNWRVVUVFVRiIIjZmZREQAAABGBGIgVFERVRERDNEIjMzMzMzZmRERGREM0MhM2d4Z2VViHRE" +
        "QzRHd1ERERExEAAAARFVEREREXEQAAAAAAAAAAAAAAAAAAARE1ZlVTVERVWIgiZmZhEQAAAAEREREVVVREVmRENEEjMzMzMzNYhUREVURERDRmd4h3d3eHFE" +
        "REREVVQREREXEQAAARVVEREREREQAAAAAAAAAAAAAAAAAAABEURVVVMzNERYiGZmZhEQAAAAAREREUVVZlVmZkREEjMiMzMzMzhUVERVVERDR2Z3d3eXZ2FE" +
        "RDNERVFEEREXcRAAABVVUREREREQAAAAAAAAAAAAAAAAAAAAERREQVVTMzRERoZmZhEAAAAAABEREURVZmZmZURBQiMzIzMzIiEUVFVVVURER3dmd3eZUzET" +
        "REQ0RFZmFhERdxEAABFlVREREREQAAAAAAAAAAAAAAAAAAAAARERETNVUzNEFEVWZmEAAAAAAAERERVVVlZlVTQzFEEzMzMzMyNEEiJVy0RFTXd2V3d2QzNB" +
        "M0Q0REZmZmEREREAAAEWZlERERERAAAAAAAAAAAAAAAAAAAAARFREREzVTNEZEM1UVEQAAAAERERERFVVVVVVTMzFBMzMzMzNFVEREQkS7RFXcx1VVEVUzRB" +
        "ETM0RERmZmYREREAAAAWZmZmEREREAAAAAAAAAAAABEQAAAAABVVFWURNVU0ZkMzVVQRAAABERMRERFFVVVVVUMzMXEWEzMzNERVREREQRREiNPMVRIhUzRB" +
        "EREzREQ2ZmZhEREQAAABFmZmdxEVEQAAAAAAAAABEREREAAAAAFVURYRVVVVd1MzRlVBEAABEVUzMREzNWZlVTMzMzERExMzNERFVEREREQUSIRLxVIlVTRW" +
        "YRETNEQzVmZmYRERAAAAERZmZUQUUQAAABERAAABERFXYQAAAAAVVVERVVVER1VTNmVUQRERExRVNVEzM2ZmVDMzREEREUE0MzREQzNERETERNRETMZlVVVm" +
        "ZhERNERDRVZmZhEREAAAARVWEVMzURAAABEREQAAEURRFhAAAAABFVVRFlM0RERERmVRRlEREzREVVURNDNmZDNDREERERE0RDMzNDMzREQzRE3ERNxmaXd4" +
        "ZhERETRERGZVZmUREREAABFVERERERAAAAEVFXERERRBEREAAAAAAVVViFQzRERERGZlVmZRFTNEVVVVREM2ZkREREQREREUFEREMzRDNEMzREvN29sVaZd4" +
        "hmERERNFRERmVVUxERERERFmEREREAAAAAARFxYREREREREQAAAAABFVVVUzMURERERmZmZVVhVEVmVVQUQ2ZkNEREQUERERUURERDNEM0MzRETFTNtVVVd5" +
        "iHERERFFREMzVVUyIRFVURFWYRAAAAAAAAABERVmERERYREQAAAAAAARVVUzMTRERDNERmZUVWZVVmZmVVFVVkM0REQUEQAAFVJERDMzNEMzRERWZERVVVFp" +
        "mGERERETFERDM1RDMjFFVVUWZhEAAAAAABEREREWZhEREWERAAAAAAABFVVTERERREQ0RFZkRGZmVVZmZmVREVRERBRBEQAAAVEiFDMzZEQzRERGZmRGZVVR" +
        "VmFhERERQUREM0RDMzM0VVVWZhEQAAAAARERERERZmYRERZhEAAAAAAAEVVREREREURERVREREVmZmZmZmZmURVSREREERAAABYWVRMTNmQzNEERZmZmZlVR" +
        "FVFREAAAEUEURDREMzMxRVVWdmERAAAAARFEQREREWZhEREUEQAAAAAAARVVERAAARFERFREREVVVmZmZmZmVVFVIiMRYWEAAAEUUWEUMWYzMiIRFmZmZmVV" +
        "FhUREAAAARRUEzREQ0RERFZmZ3ZhEAAAARUURBEREVZVURERURAAAAAAAAF1EREAABERQUFEREVVVVZmZmZlVXdVQyMxFUEQAAARV4ERExEhMzIjRBZmZlVR" +
        "FhEREQAAABFWURNERDNEREVmZmZkQRAAABFVREQRERREVRERFVEAAAAAAAABVhEQAAEREViIFEVURFZmZnZmVVd0REMWEUQRAAABETERERESIjMzNERGZmUx" +
        "IUEREQAAAAEWYREURDMzRERmZmZWZEEQAAERFVNFERhEREEREVURAAAAAAAAEWURAAARERGIiIYzNERVZEd1VVd0REQzQRRBAAAAFmQREREVEiMzMzRERmQR" +
        "IiEREAAAAAABZhERFEREFERmZmZlVlURAAAREUUzVRiEREEREVVVEAAAAAAAABERERERERVYiIiIMTRERERVVVVVVERDMxVXEAAAEWZhEREZkTIjMzNEREQT" +
        "MiEREQAAAAAAEREREURERFVERFVVVVVRERERiBRERViBVWQRERVEUQAAAAAAAAARERERVhEzaIiIiIMzREREVVVVVEQUMzFVEAAAAWaHERERVRMzMzMzQxMz" +
        "MyWBERAAAAAAARERERREREhVREVVVVVRERERiIFEIkGBVVZhERdmQRAAAAAAAAAAAAABFRVTM4iIiIgzQ0RERVVVREM0RDOIcQAAARWIgREREXMzMzMzMzMz" +
        "IjGIgREAAAAAABGBERQVRESIZUREVVVVURERFRcRQkUYhVZmYRFmZhEAAAAAAAAAAAAAARYVQziIiIiENDREREVVRFU0M0Q4gRAAABFxgRERGBFRMzMzMzMz" +
        "MiMYiHURAAAAAAERcRFEVURFZmVEVVVWZhERFhZhETVVaFVmZREWZmEQAAAAAAAAAAAAAAEVREOIiIiIRDRDNERFVVVERDQxURAAAAEREREREXiIMzMzMzND" +
        "MzMxiGEUEAABERERgRERRFRFVVZmVVVmZmYRERFhFxM1VVVVRlUVZmYRAAAAAAAAAAAAAAABVUQYiIiIhEVVUzRFVVVEREQzMRAAAAABERERExEYUTMzMzM0" +
        "QzQzFEFBURERERERiBERF0REVVVWZmZmZmZmERRFUXETNUVVVEVVVVZhAAAAAAAAAAAAAAAAEVVSKIiIhEVVVTM1VRVTNEREMxAAAAAAAAAAETRERDMzNEMz" +
        "NERDIUREFRERFERBiBERERFERlREZWZmZmZmFhEVVBEUMyJFVBVRVVURAAAAAAAAAAAAAAAAARVVIlGIhEVVVEREVViIM0RERBEAAAAAAAAAARNEREMzMzRD" +
        "M0REIiRERFURREREFhERERGIRGZURFVWZmZmZmVVREUVUSJEVERVVVFRAAAAAAAAAAAAAAAAABVVVVVUVVVVVERERFiIcTZEREEQAAAAAAAAABETRERDMzNE" +
        "REREMzRERCJREURERRYREREYhEVmVERVVVVVZkVVVER3VURBRERmVVVREAAAAAAAAAAAAAAAAAEVVVVVRVVVVUQURFaIgVZmYUQRAAAAAAAAAAERM0NERTMz" +
        "REREQzREERIlVVREUVZREREYgVVVVUQ0VVVVVWRBVURHdVNERERGVVUzEQAAAAAAAAAAAAAAAAABFVVVJVVVVURERBZoiFRmYRRBEAAAAAAAAAAREzMzNEVU" +
        "REQzRDM0MzREVVVURVZVERERERFVVVVEMzRFVVZERVVVd3MzRVVDNFUzMQAAAAAAAAAAAAAAAAAAARVVVSVVVEVERBERGIREZhZFEAAAAAAAERERETREMzRF" +
        "VERTNEQzMzRERVVVRGZVMxERERERVVVVVDNEVVVmVURFaHFTNEVhMzVRMRAAAAAAAAAAAAAAAAAAABFVVSIlVEVVVBERERgzNVFmEQAAAAAAF3EREUREQzRE" +
        "RGZVREREMzNERFVVVFZVVTEREREREVVVVmRERmVWZURESIhVVVZmURERERAAAAAAAAAAAAAAAAAAAAEVVVF1NERVVREAAAETM1FmYRAAAAAAERGBEURERDM0" +
        "RERmVUREMzMzRFVVVVZVVVVVEREREVVXVWZURmZVVVRERIhFVVVWURERERAAAAAAAAAAAAAAAAAAAAARVVEREURVVREAAAARM0QWZhAAAAAAETRIhURFVDMz" +
        "NERFVVREMxMzM1VVVWZmVVVVVRERERFVd1VVRGYVVVVTRERDNVVVVREAAAAAAAAAAAAAAAAAAAAAAAABV2EZERRFVREQAAABEURVVREAAAAAAURERhRERVM0" +
        "QiREVVVUQzMzMzVVVVVmZVVVVRVRERYVV3dVVEFVVVREM0MzMzEWNREAAAAAAAAAAAAAAAAAAAAAAAAAAREREREREVERAAAAEWRFVREAAAAAARRERGZmREVU" +
        "M0I0RFVERDMzMzNFVVVWZVVVZmZlFVERVXd3EREVVWZERENFUzMxERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEWFREAAAEWZVUREAAAAAABFVVVZmZEZm" +
        "RDQzREVUREMzNDMzZlVVVVVVVmZmZWFRVVZmYREXZlZVVYhVUzMzEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARFVEQAAFmZVVREAAAAAAAFVVlVmZlVm" +
        "ZEQzNERFREMiM0QzNEREVVVVVVZmZmZlUVVmYRdxFoVVVVWGUjMzMQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVERAAAWYRVVEQAAAAAAEVVWZmZlVW" +
        "ZEREQ0REREMyJEREMzM0RFVVVVVWZmZlRRVWZhF3EYiFVVQREREREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWFREAAAERFVURAAAAAAAVFVZmZmVW" +
        "ZUREREREREQyI0REREQzNEREVVVRVmZVRVFVZhFxEViBFVVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARYVEQAAAAEVVREAAAAAARVVZmZmZm" +
        "ZkREREREREMyJENEREQzNEREMzVUUUREREUWZmgREYGBERVVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREQAAAAARZWEQAAAAABFVVWZmZm" +
        "ZmREREREREMyJEQ0RERERDQ0RDMxRBREREQxZ2iBGIFREREVgQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAAABFmYRAAAAAAFmVVVmZm" +
        "ZmZEREREREQxIUREM0REREMzREQzRERERERBEXd4EYgREREXeBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEWZhEAAAAAEWZlVmZm" +
        "ZmZlRERBEUNCMTFEMzNEREQxEUMzNEREREQhERFmeIiBEAABF5EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARZhEREQAAARZmZmZm" +
        "ZmZmRVRBERERERFEQTMTREQ0RVEzM0REVEQiEREWZmZhEAAAEXEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFhERERERERZmZmZm" +
        "ZmZWVFVRERERERERQVFBRBFDNRQzM0REVUREERERVoZmEAAAARaBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEUERERERERZmZmZm" +
        "ZmZlVlRBEAAAAAABcVZBRBREERFDM0RERVREQRERVVFmYQAAABFVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEUQRERERERFmZmZm" +
        "ZmZmZVZEEAAAAAAAAWYVFhERFmVEEzRERFVERBERFVcXcRAAAAAVEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEVVBEREWERFmZmd2" +
        "ZmZmZVVTMQAAAAAAABZhdREREVERRDREREREREERERdxdxEAAAABFBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABF1VWERERZmZmZmZ2" +
        "ZmZmVVVTMRAAAAAAAAFmFBERERRVRENERERERBcRERF3dxEAAAAAEXEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABF3hVERERVmZmZmZm" +
        "ZmZlVVVVEREAAAAAAAARZEERERFFVEVDRERERBYQAAARZmEQAAAAARYQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARGHiBERERFWZmZmZm" +
        "ZmZlVWVVERERERAAAAABEREQAAEUVUVURENEFEQRAAABFmERAAAAABFhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARGIgRERERFVdmZmZm" +
        "ZmZmVmZlEREREREQAAAAERURAAARREVURFMzQUERAAAAEWYREAAAAAERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERWIEREREREVd2ZmZm" +
        "dmZmVmZlURERERERAAAAARVREAABFEVVVVUzNFURAAAAAWZREQAAAAAREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVVVURAAAREVV2ZmZV" +
        "Z2ZmVmZkVVERERVVEAAAAVUVEQAAFVVVVVVlVVVRAAAAABZmVREAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVVVEQAAABFVVmZlVm" +
        "VndmVVVURVERERFVUQAAABFVERERFVVVVVVWZlVREAAAABEWZlVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVVVEAAAAAEVVWZmVW" +
        "ZmZmVVVVVVEREVVVUQAAAAEVURERFVVVVVVVVVZlEQAAABVRV3dVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVEQAAAAAVVXd3Zm" +
        "VmZmZnZlVVUREVdVUQAAAAAXVRERFVFVVVVWZWVlURAAABVREXd1UQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVVVRAAAAAVVXd3Zm" +
        "ZWZmV3dnVVURFVcREQAAAAABVRUREVVVVVVVVmZWVVERERVRERd1VRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVFVEAAAABVXd2ZV" +
        "VmVmVXd3dVVRVVVRAAAAAAAAARUVURVWZlVVVWZmZlURFRFVERFVVREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVFVEQAAARVXd3ZV" +
        "VWVlVWZ3ZVVVVVd1EAAAAAAAAAEVVVVVZmVVVVVmZmVRVVVVERFVVREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVFRVRAAAVVVd3Zl" +
        "VVVlVWZmZVVVVVV1UQAAAAAAAAARVVVVVVVVVVVXZmZlVVVREREVVVURAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVVRFVEREVVVVXZV" +
        "VVVVV3dlVVVVVVVVUQAAAAAAAAABFVVVVVVVVVVVV2d2VWZVURFVVRFVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVVUVVVUVVVVVVV" +
        "VVVVV3d3VVVVVUVVURAAAAAAAAAAFVV2VWZVVVV3Zmd2ZmZmVVVVVUEVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARRBRERERERERE" +
        "EUQUR3dEREREEUFEREEAAAAAAAAAFEV3ZlZmRFV3d2Z3ZmZmZUREREFERBEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARFERERERERE" +
        "QUQRREREQURERBERR1QQAAAAAAAAABEUVmVWREZ3d3ZnREdldldHREQURBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAURERERERE" +
        "REREREREREREERAAARZBAAAAAAAAAAAWURERREYWYRF3ZEQRFEFBVkRBRBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERER" +
        "EREREREREREREAAAAAARAAAAAAAAAAAAEQAAARNBERFFZhEREREREWERERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARAAABEVYQAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==" }
    ];
    const IW2_W = 174, IW2_H = 130, IW2_FOX = 87, IW2_FOY = 127, IW2_HY = -86;
    const IW2_TIPS: number[][] = [[-87, -78], [-56, -101], [-40, -114], [-8, -114], [15, -118], [46, -127], [53, -114], [71, -82], [86, -44], [81, -36], [-65, -16], [-86, -58]];
    const IW2_CHIPS: number[][] = [[-11, -49], [19, -51], [3, -39], [-25, -75], [35, -76], [-51, -65], [-63, -79], [61, -51], [68, -63], [-43, -83], [73, -47], [46, -113]];
    const IW2_DAT =
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEzMxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAE3MxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAABEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEQAAARAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERAAEREAAAAA" +
      "AAAAAAAAAAAAAAAAAAAREAAAAAAAAAAAAAAAERAAAAAAEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABERETJhEAFkEQAAAAAAAA" +
      "AQAAAAAAAAAAAAABAAAAAAAAAAAAAAAREREAAAABERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERYzQnERAXMQAAAAAAAAERAA" +
      "AAAAAAAAAAAAABEAAAAAAAAAABERcRIQAAEREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEZRDFGFSsREaQRAAAAAAAAEREAAAAA" +
      "AREQAAAAAREQAAAAAAAAARFxEQEAABsREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEREUQREVy7WqNxAAAAAAAAElEQAAAAERZh" +
      "EAAAARRRAAAAAAAAETcREAAAASsRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAREREQARa7GKMhEAAAAAAAETcQAAABFVUkEQAA" +
      "ARIREAAAAAABFTEQAAAREiIRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAABG7uKkUEAAAAAAAEUYQAAABZHhURxAAARUY" +
      "EQAAAAABMREAAAEiIrsQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABGLtaVEEQAAAAARFTEQAAEVNmh2MREAABFBERAA" +
      "AAARNBAAARERYREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARlSRCRHEQAAAAERFxEAABFiV2iFVBEBABFqpxAAAAAR" +
      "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" +
      "AAAREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVUdVEQAAABFVdmZWVWdmZlZmZDVRAAAVdRAAAAFVFRAAABUlVVVVZVY2UQAAAAAVVlURAAAAAB" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAbxkURAAAAAVVWZmVGZWd2ZVVVRHUQABEVVRAAAAAVYQAAAVU1VVVVZmVVEAAAAAERdmVVEAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFbvFEAAAAAAVZWZmVWZnZmVVV3V1EAAVVVUQAAAAAWsQAAFXJVVWVVVVZlEAAAABVRV3dXEAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAG7WxAAAAAAFVR3d2ZlZlZWZ2ZVV1EBFXVVEAAAAAF30QABVhVVVlVmVlZXEAAAAVUQF2dXEAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAABVVVVEAAAABVVZ3dmV1ZmZXd2dVdREVV2URAAAAAAFVEBEBUlVVVVVWZlZWUQAQFVEAFXZlEAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAABZ1FVEAAAABVXd2ZVdmVmVXd3dVZRVVVXUQAAAAABFRAVURdWZlVTdUZ1ZlURFRFVEAFXVRAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAVVRVRAAAAAVVnd2dVVlZ1Vmd2ZVVVVXdVEAAAAAAVUQFUdVZWZlRVZkdlZlUVdnVRABVVUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAVUQFVEAAAAVd3dmVWVWVVdmZlVVVXdXVRAAAAAAAWVRF1VXVlVVZVRUdkZmVVVWEQARVVVRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAVVRFVERARF1VWZ1V2VVV2dldVVVVVVVUQAAEAAAFVVRFVVkVVVmVVVVV2d2VWd1URFVVRFVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAFVVVFVVVFVV1V3VVVVVVd3d1VVVkVFVVERERURERVVERVVdFVmV1VWd2ZXdmd2ZlVVVVVBFVEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAFEFEFEREREdEREQRRBRHd0REREYRQURERERERERERERERXdmVkZEZEd3ZHV2VmZ0REREQUREEREQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFB" +
      "FERERHREREREQUQRREREQURERBQRR1REREZ3dBV0RGVkVmVWRFd3d3ZnREdldldHREQURERBABERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFERERE" +
      "RERERERERERERERERERERBQQEWRBEVYWFBFmZhVlEREURGFmFmd1RERBRBQVZEQUREQQAUREEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARERERERER" +
      "EREREREREREREREREQEAABEQABEBAQAREQERAAABE0ERAUVmEREQEQEBYREBEREAABERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";

    const loadIdx = (dat: string, w: number, h: number, store: { v: Uint8Array | null }): Uint8Array => {
      if (store.v) return store.v;
      const bin = atob(dat), n = w * h, out = new Uint8Array(n);
      for (let i = 0; i < n; i += 2) {
        const b = bin.charCodeAt(i >> 1);
        out[i] = b >> 4;
        if (i + 1 < n) out[i + 1] = b & 15;
      }
      store.v = out;
      return out;
    };
    const paintSpr = (ctx: CanvasRenderingContext2D, src: Uint8Array, w: number, h: number, pulse: number, sil: boolean, fl: boolean): void => {
      const img = ctx.createImageData(w, h), d = img.data;
      for (let i = 0, p = 0; i < src.length; i++, p += 4) {
        const v = src[i];
        if (!v) continue;
        let r = IW_PAL[v - 1][0], gv = IW_PAL[v - 1][1], b = IW_PAL[v - 1][2];
        if (IW_VIO.indexOf(v) >= 0 && !sil && !fl) {
          r = Math.min(255, r + (255 - r) * pulse * 0.45) | 0;
          gv = Math.min(255, gv + (220 - gv) * pulse * 0.35) | 0;
          b = Math.min(255, b + (255 - b) * pulse * 0.25) | 0;
        }
        if (fl) { if (v >= 14) { r = gv = b = 255; } else { r = 200 + (r >> 2); gv = 190 + (gv >> 2); b = 195 + (b >> 2); } }
        else if (sil) {
          if (v === 15) { r = 255; gv = 255; b = 255; }
          else if (v >= 11 && v <= 13) {
            r = Math.min(255, r + (255 - r) * pulse * 0.45) | 0;
            gv = Math.min(255, gv + (220 - gv) * pulse * 0.35) | 0;
            b = Math.min(255, b + (255 - b) * pulse * 0.25) | 0;
          } else if (v === 14) { r = (r * 0.92) | 0; gv = (gv * 0.90) | 0; b = (b * 0.88) | 0; }
          else { r = (r * 0.86) | 0; gv = (gv * 0.80) | 0; b = (b * 0.74) | 0; }
        }
        d[p] = r; d[p + 1] = gv; d[p + 2] = b; d[p + 3] = 255;
      }
      if (sil) {
        const copy = new Uint8ClampedArray(d);
        const at = (x: number, y: number): number => (x < 0 || y < 0 || x >= w || y >= h) ? 0 : src[y * w + x];
        for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
          const i = y * w + x, p = i * 4;
          if (!copy[p + 3]) continue;
          const v = src[i];
          const empty = (dx: number, dy: number): boolean => at(x + dx, y + dy) === 0;
          let r = copy[p], gv = copy[p + 1], b = copy[p + 2];
          if (v < 11 || v === 14) {
            if (empty(-1, 0) || empty(-1, 1) || empty(0, 1) || empty(-1, -1)) {
              r = (r + (220 - r) * 0.40) | 0; gv = (gv + (120 - gv) * 0.28) | 0; b = (b + (48 - b) * 0.12) | 0;
            }
          }
          if (v !== 15) {
            let near = false;
            for (let dy = -2; dy <= 2 && !near; dy++) for (let dx = -2; dx <= 2; dx++) if (dx * dx + dy * dy <= 5 && at(x + dx, y + dy) === 15) { near = true; break; }
            if (near) { r = Math.min(255, r + 40); gv = Math.min(255, gv + 12); b = Math.min(255, b + 55); }
          }
          d[p] = r; d[p + 1] = gv; d[p + 2] = b;
        }
      }
      ctx.putImageData(img, 0, 0);
    };
    const shadowAtFeet = (): void => {
      g.fillStyle = "rgba(0,0,0,0.4)";
      for (let dx = -24; dx <= 24; dx++) {
        const hh = Math.max(1, 3.2 - Math.abs(dx) / 9);
        g.fillRect(dx, 0, 1, hh | 0);
      }
    };
    const pose1 = (): number => {
      if (iw.hurt > 0) return 4;
      if (iw.st === "roar") return 1;
      if (iw.atk === "slam" && iw.st === "wind") return 1;
      if (iw.atk === "slam" && iw.st === "atk") return 2;
      if (iw.atk === "throw" && (iw.st === "wind" || iw.st === "atk")) return 3;
      return 0;
    };
    const drawSpr = (which: 1 | 2, smoke: boolean): void => {
      const pose = sil ? 0 : (which === 1 ? pose1() : 0);
      const P1 = IW1P[pose] || IW1P[0];
      const w = which === 2 ? IW2_W : P1.w, h = which === 2 ? IW2_H : P1.h;
      const fox = which === 2 ? IW2_FOX : P1.fox, foy = which === 2 ? IW2_FOY : P1.foy;
      const dat = which === 2 ? IW2_DAT : P1.dat;
      const store = which === 2 ? iw2Store : iw1Stores[pose];
      const idx = loadIdx(dat, w, h, store);
      if (!store.cvs) {
        store.cvs = document.createElement("canvas");
        store.cvs.width = w; store.cvs.height = h;
        store.ctx = store.cvs.getContext("2d");
        if (store.ctx) store.ctx.imageSmoothingEnabled = false;
      }
      const pulse = 0.55 + 0.45 * Math.sin(t * 4.2);
      const pulseUse = which === 2 ? pulse : ((pose === 1 || pose === 2) ? 0.7 + 0.3 * Math.sin(t * 5) : 0.35 + 0.2 * Math.sin(t * 3.2));
      const key = (sil ? "s" : fl ? "f" : "n") + (pulseUse * 8 | 0) + "p" + pose + (which === 2 && trans > 0 ? "t" : "");
      if (store.ctx && store.key !== key) {
        store.key = key;
        paintSpr(store.ctx, idx, w, h, pulseUse, sil, fl);
      }
      g.save();
      if (!sil) {
        g.translate(Math.round(Math.sin(t * 1.2)), Math.round(Math.sin(t * 1.6)));
        g.scale(1, 1 + Math.sin(t * 1.6) * 0.02);
        shadowAtFeet();
      }
      if (store.cvs) g.drawImage(store.cvs, -fox, -foy);
      if (smoke) {
        for (let i = 0; i < IW2_TIPS.length; i++) {
          const tip = IW2_TIPS[i];
          for (let j = 0; j < 3; j++) {
            const k = (t * 0.55 + j * 0.27 + i * 0.13) % 1;
            const sx = tip[0] + Math.sin(t * 2.1 + i + j) * 2;
            const sy = tip[1] - k * 14;
            const a = (1 - k) * 0.55;
            g.fillStyle = `rgba(18,14,20,${a.toFixed(3)})`;
            g.fillRect(Math.round(sx), Math.round(sy), 1 + (k > 0.55 ? 1 : 0), 1);
            if (k > 0.35) {
              g.fillStyle = `rgba(36,30,40,${(a * 0.5).toFixed(3)})`;
              g.fillRect(Math.round(sx + 1), Math.round(sy - 2), 1, 1);
            }
          }
        }
        const barkC = ["74,58,56", "92,74,70", "56,43,44", "40,30,32"];
        for (let i = 0; i < IW2_CHIPS.length; i++) {
          const c = IW2_CHIPS[i];
          for (let j = 0; j < 2; j++) {
            const k = (t * 0.38 + j * 0.47 + i * 0.11) % 1;
            const sx = c[0] + Math.sin(t * 1.7 + i * 1.3 + j) * 2 + k * ((i % 2) ? 3 : -2);
            const sy = c[1] + k * 22;
            const a = (1 - k) * 0.9;
            g.fillStyle = `rgba(${barkC[(i + j) % 4]},${a.toFixed(3)})`;
            const bit = k < 0.55 ? 2 : 1;
            g.fillRect(Math.round(sx), Math.round(sy), bit, 1);
            if (k < 0.65) {
              g.fillStyle = `rgba(${barkC[(i + j + 1) % 4]},${(a * 0.85).toFixed(3)})`;
              g.fillRect(Math.round(sx + (j ? 1 : -1)), Math.round(sy + 1), 1, 1);
            }
          }
        }
      }
      g.restore();
    };

    if (sil) {
      drawSpr(1, false);
    } else if (ph === 2) {
      if (trans > 0.03) {
        const u = Math.min(1, trans);
        drawSpr(1, false);
        g.save(); g.globalAlpha = alpha * (1 - u);
        drawSpr(2, true);
        g.restore();
      } else {
        drawSpr(2, true);
      }
    } else {
      drawSpr(1, false);
    }
    if (trans > 0) {
      const u = Math.min(1, trans);
      const gy = IW2_HY + 18;
      for (let i = 0; i < 14; i++) { const ang = i * 0.45, L = 20 + u * 60, x1 = -Math.sin(ang) * L, y1 = gy + Math.cos(ang) * L - 6; stamp(0, gy, x1, y1, 1.8, 0.7, "v", (240 * (1 - u * 0.2)) | 0); stamp(0, gy, x1, y1, 0.8, 0.4, "w", (160 * (1 - u)) | 0); }
      for (let j = 0; j < 18; j++) { const a = j * 0.35 + t, d = 16 + u * 66 + (j % 3) * 8, bx = -Math.sin(a) * d, by = gy - 32 + Math.cos(a) * d * 0.7; ell(bx, by, 2.6, 1.6, "k", (220 * (1 - u)) | 0); dot(bx - Math.sin(a) * 4, by - 5, "s", (180 * (1 - u)) | 0); }
    }
    g.restore();
  }
  // espina de Iwia: estrella magenta que gira, borde negro, halo que late y estela (distinta de las hojas, que son verdes/ocre y caen lento)
  function foeShot(px: number, py: number, vx: number, vy: number): void {
    const pu = 0.5 + 0.5 * Math.sin(sT * 16 + px * 0.2), vl = Math.hypot(vx, vy) || 1, ux = vx / vl, uy = vy / vl;
    g.fillStyle = `rgba(255,40,190,${0.2 + 0.2 * pu})`; ell(px, py, 7, 7);
    rect(px - ux * 6 - 1, py - uy * 6 - 1, 2, 2, "rgba(255,110,220,0.75)"); rect(px - ux * 10, py - uy * 10, 1, 1, "rgba(255,110,220,0.5)");
    if (Math.floor(sT * 12 + px * 0.05) % 2 === 0) { rect(px - 4, py - 1, 9, 3, "#14000c"); rect(px - 1, py - 4, 3, 9, "#14000c"); rect(px - 3, py, 7, 1, "#ff2ec4"); rect(px, py - 3, 1, 7, "#ff2ec4"); }
    else { rect(px - 3, py - 3, 7, 7, "#14000c"); rect(px - 2, py - 2, 5, 5, "#ff2ec4"); rect(px - 3, py - 3, 1, 1, "#ff2ec4"); rect(px + 3, py - 3, 1, 1, "#ff2ec4"); rect(px - 3, py + 3, 1, 1, "#ff2ec4"); rect(px + 3, py + 3, 1, 1, "#ff2ec4"); }
    rect(px - 1, py - 1, 3, 3, "#ffe6f6"); rect(px, py, 1, 1, "#ffffff");
  }
  function drawEnt(e: Ent): void {
    const x = R0(e.x), y = R0(e.y), w = e.fl > 0;
    g.fillStyle = "rgba(0,0,0,0.3)"; ell(x, y, e.r + 1, 2);
    if (e.elite) { g.fillStyle = "rgba(170,80,255,0.35)"; ell(x, y - 8, e.r + 5, e.r + 4); }
    if (e.k === "sombra" || e.k === "lazo") { /* los guardianes de pluma ("lazo") usan el mismo dibujo que la sombra negra */ const c = w ? "#fff" : "#1a1024"; rect(x - 5, y - 13, 10, 9, c); rect(x - 6, y - 10, 12, 6, c); for (let i = 0; i < 3; i++) rect(x - 5 + i * 4, y - 4 + Math.sin(sT * 8 + i) * 1, 2, 3, w ? "#fff" : "#2a1a3a"); rect(x - 3, y - 10, 2, 2, "#ff3a2a"); rect(x + 1, y - 10, 2, 2, "#ff3a2a"); }
    else if (e.k === "murci") { const fy = y - 14 + Math.sin(e.t * 6) * 2, up = Math.sin(e.t * 20) > 0, c = w ? "#fff" : e.st === "w" ? "#5a1a2a" : "#221428"; rect(x - 2, fy - 2, 5, 4, c); if (up) { rect(x - 8, fy - 4, 6, 2, c); rect(x + 3, fy - 4, 6, 2, c); } else { rect(x - 7, fy, 5, 2, c); rect(x + 3, fy, 5, 2, c); } rect(x - 1, fy - 1, 1, 1, "#ff4a2a"); rect(x + 1, fy - 1, 1, 1, "#ff4a2a"); }
    else if (e.k === "espinero") { const c = w ? "#fff" : "#2a3a1e"; rect(x - 6, y - 9, 12, 9, c); rect(x - 4, y - 12, 8, 3, c); rect(x - 7, y - 6, 1, 3, "#9a7aa0"); rect(x + 6, y - 6, 1, 3, "#9a7aa0"); rect(x - 1, y - 15, 2, 3, "#9a7aa0"); rect(x - 3, y - 10, 6, 3, e.st === "w" ? (Math.floor(e.t * 20) % 2 ? "#ffd21a" : "#ff4a2a") : "#5a1a3a"); }
    else if (e.k === "guardian") { const c = w ? "#fff" : "#3a3836"; const sh2 = e.st === "w" ? rnd(-1, 1) : 0; rect(x - 8 + sh2, y - 18, 16, 18, c); rect(x - 10 + sh2, y - 14, 3, 8, c); rect(x + 7 + sh2, y - 14, 3, 8, c); rect(x - 6 + sh2, y - 18, 6, 3, "#3a6a40"); rect(x - 2 + sh2, y - 13, 4, 3, e.st === "w" || e.st === "c" ? "#ff3a1a" : e.st === "r" ? "#ffd21a" : "#a02010"); if (e.st === "r") tx("!", x, y - 30, "#ffd21a", 8, 1); }
    else { if (e.st === "camo") g.globalAlpha = 0.22 + 0.08 * Math.sin(sT * 12); drawCorteza(x, y, e, w); g.globalAlpha = 1; }
    const hy = y - (e.k === "murci" ? 24 : e.k === "guardian" ? 24 : e.k === "jaguar" ? 24 : 18);
    if (e.hp < e.max && e.k !== "jaguar") { rect(x - 7, hy, 14, 2, "#200808"); rect(x - 7, hy, 14 * clamp(e.hp / e.max, 0, 1), 2, "#e84a4a"); }
    let ix = x - 6; if (e.pois > 0) { rect(ix, hy - 4, 2, 2, "#8cff5a"); ix += 3; } if (e.bleed > 0) { rect(ix, hy - 4, 2, 2, "#ff5050"); ix += 3; } if (e.burn > 0) { rect(ix, hy - 4, 2, 2, "#ffa030"); ix += 3; } if (e.mark > 0) rect(ix, hy - 4, 2, 2, "#ff5a12");
    if (e.stun > 0) for (let i = 0; i < 3; i++) { const a = sT * 6 + i * 2.1; rect(x + Math.cos(a) * 6, hy - 2 + Math.sin(a) * 2, 1, 1, "#ffd21a"); }
  }

  function etsaFrame(): number[] {
    const sideV = Math.abs(P.fx) >= Math.abs(P.fy) * 0.8;
    if (P.moving) { const k = Math.floor(P.anim * 8) % 4; return sideV ? [1 + k, P.fx < 0 ? 1 : 0] : [5 + k, 0]; }
    return sideV ? [0, P.fx < 0 ? 1 : 0] : [5, 0];
  }
  function drawPlayerTop(): void {
    const x = R0(P.x - camX), y = R0(P.y - camY);
    g.fillStyle = "rgba(0,0,0,0.35)"; ell(x, y, 6, 2);
    if (P.inv > 0 && P.dash <= 0 && Math.floor(P.inv * 20) % 2 === 0) return;
    const [f, fl] = etsaFrame();
    const bob = !P.moving && Math.floor(P.anim * 2) % 2 ? 1 : 0;
    drawEtsa(x, y + bob, f, fl === 1, hurtFl > 0.15);
    const a = Math.atan2(P.fy, P.fx);
    if (P.wpn === 0 && f >= 5) { g.strokeStyle = "#563822"; g.lineWidth = 1.5; g.beginPath(); g.moveTo(x, y - 18); g.lineTo(x + Math.cos(a) * 14, y - 18 + Math.sin(a) * 14); g.stroke(); }
    if (P.wpn === 1) { const ex = P.slash > 0 ? 8 : 0; g.save(); g.translate(x, y - 14); g.rotate(a); rect(-4 + ex, -1, 18, 2, "#7a4a24"); rect(14 + ex, -2, 4, 4, "#d8d0c0"); rect(-2 + ex, 1, 2, 3, "#e8262b"); rect(1 + ex, 1, 2, 3, "#2a74e8"); g.restore(); }
    drawWornCollar(x, y + bob, f, fl === 1);
    if (P.slash > 0) { g.strokeStyle = `rgba(255,240,200,${P.slash * 6})`; g.lineWidth = 2; g.beginPath(); g.arc(x, y - 12, 22, a - 1, a + 1); g.stroke(); }
    if (P.sh) { g.save(); g.translate(x + P.fx * 9, y - 12 + P.fy * 7); g.rotate(a); g.fillStyle = "#5a3418"; ell(0, 0, 3, 9); for (let i = -6; i <= 6; i += 3) rect(-1, i, 2, 1, (i / 3) % 2 ? "#b5201c" : "#111"); g.restore(); }
    if (relFlash > 0) { g.globalAlpha = clamp(relFlash / 0.28, 0, 1); g.strokeStyle = "#ffd21a"; g.lineWidth = 1; g.beginPath(); g.ellipse(x, y - 12, 10, 16, 0, 0, 6.283); g.stroke(); g.globalAlpha = 1; }
  }

  // ---------- mecánicas únicas: 4.1 río crecido, 4.2 selva de noche, 4.3 ceibo gigante, 4.4 pantano, 4.5 trampas de Iwia, 4.6 persecución ----------
  function edgeP(x: number, y: number): number[] { const dx = x - W / 2, dy = y - H / 2, kx = Math.abs(dx) > 0.01 ? (W / 2 - 10) / Math.abs(dx) : 1e9, ky = Math.abs(dy) > 0.01 ? (dy > 0 ? H / 2 - 42 : H / 2 - 22) / Math.abs(dy) : 1e9, k = Math.min(kx, ky, 1); return [W / 2 + dx * k, H / 2 + dy * k]; }
  function spawnAbove(): number[] | null {
    for (let i = 0; i < 40; i++) { const x = rnd(2 * TS, (MW - 2) * TS), y = P.y - rnd(110, 230); if (y > 40 && !boxHit(x, y, 6) && !fallTile(x, y)) return [x, y]; }
    return null;
  }
  function fallP(): void {
    const wtr = tileAt(P.x, P.y) === 8, m = lc.mech;
    burst(P.x, P.y - 4, 14, wtr ? "#a8d0e0" : "#2a1a10", 70); noise(0.3, wtr ? 800 : 200, 1, 0.05);
    P.inv = 0; P.blow = false; hurtP(Math.max(5, Math.round(R.maxHp * 0.06)), P.x, P.y);
    P.x = lastSafe[0]; P.y = lastSafe[1]; P.inv = Math.max(P.inv, 1); fallT = 0;
    flo(P.x, P.y - 34, wtr ? "¡El río te arrastró!" : m === "ceibo" ? "¡Caíste de la rama!" : "¡La losa se hundió!", "#8ac8ff");
  }
  function bfs(i0: number): void {
    flow = new Int16Array(MW * MH); flow.fill(-1); const q = new Int32Array(MW * MH); let h = 0, t = 0; q[t++] = i0; flow[i0] = 0;
    while (h < t) { const i = q[h++], x = i % MW, y = (i - x) / MW; for (const d of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const nx = x + d[0], ny = y + d[1]; if (nx < 0 || ny < 0 || nx >= MW || ny >= MH) continue; const j = ny * MW + nx; if (flow[j] >= 0 || solidT(M[j])) continue; flow[j] = flow[i] + 1; q[t++] = j; } }
    flowTg = i0;
  }
  function updMech(dt: number): void {
    const L = LV[STAGES[stageI].id]; if (!L || scene !== "top") return;
    const m = L.m;
    updArena(dt);
    zoneT -= dt;
    for (const z of zones) if (!z.seen && Math.hypot(z.x - P.x, z.y - P.y) < z.r) { z.seen = true; zoneS = z.n; zoneT = 2.6; if (m === "cascada" && z.n === "Cima de la cascada") { shake = 6; tone(70, 0.9, "sawtooth", 0.06, -20); thud(0.09); say("Una sombra enorme espera en la cima...", 3.2); } }
    // río: troncos y canoas que bajan; pararse encima te lleva con la corriente
    let onLog = false;
    for (const lg of logs) { lg.y += lg.vy * dt; if (lg.y > rvY1) lg.y = rvY0 - lg.h; }
    if (m === "rio" && P.dash <= 0) for (const lg of logs) if (Math.abs(P.x - lg.x) <= 12 && P.y >= lg.y - 6 && P.y <= lg.y + lg.h + 6) { onLog = true; if (!boxHit(P.x, P.y + lg.vy * dt, 4)) P.y += lg.vy * dt; break; }
    // trampas: losas que se hunden y jaulas que se cierran
    if (m === "trampas" || m === "cascada") {
      const ci = Math.floor(P.y / TS) * MW + Math.floor(P.x / TS);
      for (let i = 0; i < slabS.length; i++) { if (slabS[i] > 0) slabS[i] = Math.max(0, slabS[i] - dt); else if (i !== ci && slabT[i] > 0) slabT[i] = Math.max(0, slabT[i] - dt * 0.6); }
      if (M[ci] === 11 && slabS[ci] <= 0 && P.dash <= 0) { slabT[ci] += dt; if (slabT[ci] > 0.7) { slabT[ci] = 0; slabS[ci] = 2.6; noise(0.3, 300, 1, 0.05); burst(P.x, P.y, 8, "#5e5a52", 60); } }
      for (const c of cages) {
        if (c.cd > 0) { c.cd -= dt; continue; }
        if (Math.hypot(c.x - P.x, c.y - P.y) < 22 && P.dash <= 0) { c.t += dt; if (c.t > 1.4) { c.t = 0; c.cd = 6; trapT = 1.8; P.inv = 0; hurtP(8, c.x, c.y); shake = 5; thud(0.08); flo(P.x, P.y - 40, "¡Jaula de Iwia!", "#ff8a6a"); } }
        else c.t = Math.max(0, c.t - dt);
      }
    }
    // caer al agua, al vacío o por una losa hundida: daño pequeño y vuelves al último lugar seguro
    if (P.dash <= 0 && !onLog && fallTile(P.x, P.y) && (m !== "rio" || (fallTile(P.x - 5, P.y) && fallTile(P.x + 5, P.y)))) { fallT += dt; if (fallT > (m === "rio" ? 0.3 : 0.12)) fallP(); }
    else { fallT = 0; if (!onLog && P.dash <= 0 && tileAt(P.x, P.y) !== 11 && !fallTile(P.x - 5, P.y) && !fallTile(P.x + 5, P.y) && !fallTile(P.x, P.y - 5) && !fallTile(P.x, P.y + 5)) { lastSafe[0] = P.x; lastSafe[1] = P.y; } }
    // pantano: en las islas el hoacín frena a los enemigos cercanos
    pIsl = m === "pantano" && tileAt(P.x, P.y) === 13;
    if (pIsl) { if (Math.random() < 0.25) parts.push({ x: P.x + rnd(-30, 30), y: P.y + rnd(-20, 10), vx: rnd(-8, 8), vy: -12, life: 0.9, max: 0.9, c: "#9ac85a", s: 2, gr: -10 }); if (!islTip) { islTip = true; say("Isla segura: el olor del hoacín frena a los enemigos que se acercan", 3); } }
    if (m === "pantano" && tileAt(P.x, P.y) === 10 && P.moving && Math.random() < 0.3) parts.push({ x: P.x + rnd(-4, 4), y: P.y, vx: rnd(-10, 10), vy: -12, life: 0.4, max: 0.4, c: "#6a5030", s: 1, gr: 40 });
    // cueva: esporas luminosas que siguen el sendero hasta la pluma más cercana
    if (m === "cueva") {
      let tg: number[] = [exitX, exitY], bd = 1e9;
      if (!exitOpen) for (const f of feas) if (!f.done) { const d = Math.hypot(f.x - P.x, f.y - P.y); if (d < bd) { bd = d; tg = [f.x, f.y]; } }
      const ti = Math.floor(tg[1] / TS) * MW + Math.floor(tg[0] / TS); if (ti !== flowTg) bfs(ti);
      ffT -= dt; if (ffT <= 0 && ffs.length < 16 && (exitOpen || feas.some((f: Fea) => !f.done))) { ffT = 0.28; ffs.push({ x: P.x + rnd(-8, 8), y: P.y - 4 + rnd(-6, 6), t: 0, k: rnd(0, 6) }); }
      for (const f of ffs) {
        f.t += dt; const x0 = Math.floor(f.x / TS), y0 = Math.floor(f.y / TS), i0 = y0 * MW + x0; let bx = f.x, by = f.y, bv = i0 >= 0 && i0 < flow.length && flow[i0] >= 0 ? flow[i0] : 9999;
        for (const d of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const nx = x0 + d[0], ny = y0 + d[1]; if (nx < 0 || ny < 0 || nx >= MW || ny >= MH) continue; const v = flow[ny * MW + nx]; if (v >= 0 && v < bv) { bv = v; bx = nx * TS + 8; by = ny * TS + 8; } }
        const dx = bx - f.x, dy = by - f.y, dd = Math.hypot(dx, dy) || 1, sp = dd > 1 ? 62 : 0;
        f.x += (dx / dd) * sp * dt + Math.sin(f.t * 7 + f.k) * 14 * dt; f.y += (dy / dd) * sp * dt + Math.cos(f.t * 6 + f.k) * 14 * dt;
      }
      ffs = ffs.filter((f: { x: number; y: number; t: number }) => f.t < 2.8 && Math.hypot(f.x - tg[0], f.y - tg[1]) > 10);
    }
    // cueva y cascada: estalactitas / rocas que caen (sombra de aviso 1.1 s), gotas en las pozas y rugido de la cascada
    if (m === "cueva" || m === "cascada") {
      rkT -= dt; rrT -= dt;
      const cwx = (CQ.x0 + CQ.x1 + 1) * 8, cwy = (CQ.y1 + 1) * TS;
      const near = m === "cueva" || (P.y > CQ.y0 * TS - 40 && P.y < (CQ.y1 + 12) * TS && P.x > (CQ.x0 - 8) * TS && P.x < (CQ.x1 + 9) * TS);
      if (rkT <= 0 && near && arena.st !== 1 && !exitOpen) {
        rkT = m === "cueva" ? rnd(2.8, 4.2) : rnd(2.4, 3.6);
        for (let n = 0; n < 14; n++) {
          const a = rnd(0, 6.283), d = rnd(14, 54), x = P.x + P.fx * 14 + Math.cos(a) * d, y = P.y + P.fy * 10 + Math.sin(a) * d * 0.8, tt2 = tileAt(x, y);
          if (!boxHit(x, y, 5) && !fallTile(x, y) && tt2 !== 8 && tt2 !== 17 && tt2 !== 14) { rks.push({ x, y, t: 0, k: m === "cueva" ? 0 : 1, hit: false }); break; }
        }
      }
      if (m === "cueva" && rrT <= 0) {
        rrT = 0.4;
        const c0 = Math.floor(P.x / TS), r0 = Math.floor(P.y / TS), pu: number[] = [];
        for (let yy = r0 - 6; yy <= r0 + 6; yy++) for (let xx = c0 - 9; xx <= c0 + 9; xx++) if (xx >= 0 && yy >= 0 && xx < MW && yy < MH && M[yy * MW + xx] === 5) pu.push(yy * MW + xx);
        if (pu.length && rks.length < 12) { const i = pu[Math.floor(Math.random() * pu.length)]; rks.push({ x: (i % MW) * TS + 8, y: Math.floor(i / MW) * TS + 9, t: 0, k: 2, hit: false }); }
      }
      if (m === "cascada") {
        const dd = Math.hypot(P.x - cwx, (P.y - cwy) * 0.7);
        if (rrT <= 0) { rrT = 0.5; const vol = clamp(1 - dd / 330, 0, 1) * 0.045; if (vol > 0.004) noise(0.7, 650, 0.45, vol); }
        if (dd < 260 && Math.random() < 0.55) parts.push({ x: rnd(CQ.x0 * TS, (CQ.x1 + 1) * TS), y: cwy + rnd(-6, 10), vx: rnd(-10, 10), vy: rnd(-28, -8), life: 0.9, max: 0.9, c: "#e8f6fb", s: 2, gr: -6 });
      }
      for (const r of rks) {
        r.t += dt;
        if (r.k === 2) { if (!r.hit && r.t >= 0.3) { r.hit = true; if (Math.hypot(r.x - P.x, r.y - P.y) < 160) tone(1700 + rnd(-300, 300), 0.05, "sine", 0.012, -700); } continue; }
        if (!r.hit && r.t >= 1.1) {
          r.hit = true; shake = Math.max(shake, 3); thud(0.04); burst(r.x, r.y - 3, 10, r.k === 0 ? "#6a5c4e" : "#c8e6f0", 70, 120);
          if (Math.hypot(P.x - r.x, P.y - r.y) < 11 && P.dash <= 0 && hurtP(8, r.x, r.y)) flo(P.x, P.y - 44, r.k === 0 ? "¡Estalactita!" : "¡Roca de la cascada!", "#ffb08a");
        }
      }
      rks = rks.filter((r: { t: number; k: number }) => r.t < (r.k === 2 ? 0.8 : 1.4));
    }
    // persecución: la sombra de Iwia nunca se detiene
    if (m === "caza") {
      chs.t += dt; chs.hc -= dt; chs.st -= dt;
      if (!chs.on && chs.t > 3.5) { chs.on = true; shake = 6; tone(70, 0.9, "sawtooth", 0.06, -20); say("¡La sombra de Iwia despertó! Nunca se detiene: sopla rápido y huye", 3.2); }
      if (chs.on && chs.st <= 0) {
        const dx = P.x - chs.x, dy = P.y - chs.y, d = Math.hypot(dx, dy) || 1, sp = d > 130 ? 115 : 60;
        chs.x += (dx / d) * sp * dt; chs.y += (dy / d) * sp * dt;
        if (Math.random() < 0.5) parts.push({ x: chs.x + rnd(-10, 10), y: chs.y - rnd(4, 30), vx: rnd(-6, 6), vy: -14, life: 0.7, max: 0.7, c: "#1a0a24", s: 2, gr: -10 });
        if (d < 16 && chs.hc <= 0) { chs.hc = 1.1; if (hurtP(14, chs.x, chs.y)) { chs.x -= (dx / d) * 90; chs.y -= (dy / d) * 90; flo(P.x, P.y - 44, "¡La sombra te alcanzó!", "#ff6a4a"); } }
      }
    }
  }
  function curtainCols(cx: number, cy: number, ya: number, yb: number, alpha: number): void {
    const wx0 = CQ.x0 * TS, wx1 = (CQ.x1 + 1) * TS, wy0 = CQ.y0 * TS, wy1 = (CQ.y1 + 1) * TS, hh = wy1 - wy0;
    const sy0 = Math.max(ya, wy0, cy), sy1 = Math.min(yb, wy1, cy + H);
    if (sy1 <= sy0 || wx1 - cx < 0 || wx0 - cx > W) return;
    const n = (wx1 - wx0) / 2, BASE = ["#8fc4d8", "#9ccfe0", "#7ab4cc", "#a8d8e8", "#86bdd2"];
    g.save(); g.globalAlpha = alpha;
    const cut = (x: number, a0: number, b0: number, w: number, col: string): void => { const a = R0(Math.max(a0, sy0)), b = R0(Math.min(b0, sy1)); if (b > a) { g.fillStyle = col; g.fillRect(x - cx, a - cy, w, b - a); } };
    for (let i = 0; i < n; i++) {
      const x = wx0 + i * 2; if (x - cx > W || x + 2 - cx < 0) continue;
      const edge = i < 2 || i >= n - 2;
      cut(x, wy0, wy1, 2, edge ? "#3e6c84" : BASE[(i * 7 + (i >> 2) * 13) % 5]);
      if (edge) continue;
      for (let j = 0; j < 2; j++) {
        const sp = 60 + ((i * 37 + j * 19) % 70), len = 10 + ((i * 13 + j * 7) % 16), off = (i * 53 + j * 131) % (hh + len);
        const y = wy0 - len + ((sT * sp + off) % (hh + len));
        cut(x, y, y + len, 2, j ? "#f0fafd" : "#c4e6f2");
      }
      if (i % 3 === 0) { const sp = 45 + (i % 7) * 6, y = wy0 + ((sT * sp + i * 29) % hh); cut(x, y, y + 6, 2, "#5f9bb8"); }
      cut(x, wy0, wy0 + 3 + ((i + Math.floor(sT * 6)) % 3), 2, "#f4fcff");
      const fh = 6 + ((i * 5 + Math.floor(sT * 8)) % 6); cut(x, wy1 - fh, wy1, 2, "#eaf8fc");
    }
    g.restore();
  }
  function drawCurtain(cx: number, cy: number): void {
    curtainCols(cx, cy, CQ.y0 * TS, CQ.c0 * TS, 1);
    curtainCols(cx, cy, (CQ.c1 + 1) * TS, (CQ.y1 + 1) * TS, 1);
  }
  function drawCurtainOver(cx: number, cy: number): void {
    curtainCols(cx, cy, CQ.c0 * TS, (CQ.c1 + 1) * TS, 0.42);
    const by = (CQ.y1 + 1) * TS - cy, bx0 = CQ.x0 * TS - cx;
    if (by > -40 && by < H + 60) {
      for (let i = 0; i < 28; i++) { const r = 5 + Math.sin(sT * 3 + i) * 2, yy = by + 3 + Math.sin(sT * 2.1 + i * 1.7) * 3; g.fillStyle = "rgba(240,250,255,0.5)"; ell(R0(bx0 + 4 + i * 8), R0(yy), r, r * 0.5); }
      g.fillStyle = "rgba(220,240,250,0.10)"; ell(R0(bx0 + (CQ.x1 - CQ.x0 + 1) * 8), R0(by + 6), 150, 22);
    }
    const d = Math.hypot(P.x - (CQ.x0 + CQ.x1 + 1) * 8, (P.y - (CQ.y1 + 1) * TS) * 1.4);
    if (d < 130) { g.fillStyle = `rgba(220,240,250,${((1 - d / 130) * 0.12).toFixed(3)})`; g.fillRect(0, 0, W, H); }
  }
  function drawRks(cx: number, cy: number): void {
    for (const r of rks) {
      const x = R0(r.x - cx), y = R0(r.y - cy);
      if (x < -20 || x > W + 20 || y < -20 || y > H + 120) continue;
      if (r.k === 2) {
        if (r.t < 0.3) rect(x, y - 26 + (r.t / 0.3) * 26, 1, 3, "#a8e0f0");
        else if (r.t < 0.8) { const k = (r.t - 0.3) / 0.5; g.strokeStyle = `rgba(168,224,240,${(0.7 * (1 - k)).toFixed(2)})`; g.lineWidth = 1; g.beginPath(); g.ellipse(x, y, 2 + k * 5, 1 + k * 2.5, 0, 0, 6.283); g.stroke(); }
        continue;
      }
      if (r.hit) continue;
      const tel = Math.min(1, r.t / 1.1), blink = r.t > 0.7 && Math.floor(sT * 14) % 2 === 0;
      g.fillStyle = `rgba(0,0,0,${(0.2 + tel * 0.32).toFixed(2)})`; ell(x, y, 3 + tel * 7, 1.5 + tel * 3.5);
      g.strokeStyle = blink ? "rgba(255,230,160,0.95)" : `rgba(255,${(150 - tel * 70) | 0},70,${(0.3 + tel * 0.4).toFixed(2)})`; g.lineWidth = 1; g.beginPath(); g.ellipse(x, y, 4 + tel * 8, 2 + tel * 4, 0, 0, 6.283); g.stroke();
      if (r.t > 0.78) {
        const k = (r.t - 0.78) / 0.32, fy = R0(y - 84 * (1 - k * k));
        if (r.k === 0) { g.fillStyle = "#6a5c4e"; tri(x - 4, fy - 13, x + 4, fy - 13, x, fy); rect(x - 3, fy - 13, 2, 8, "#9a8a76"); rect(x + 1, fy - 13, 2, 6, "#4a3e34"); }
        else { g.fillStyle = "#5a6a70"; ell(x, fy - 6, 6, 6); rect(x - 3, fy - 10, 3, 2, "#9ab0b8"); rect(x - 1, fy - 22, 2, 14, "rgba(232,246,251,0.7)"); }
      }
    }
  }
  function drawGuacharo(x: number, y: number, up: boolean, dir: number): void {
    rect(x - 2, y, 5, 2, "#4a342a"); rect(x - 1, y - 1, 3, 1, "#5a4034"); rect(x + dir * 3, y, 1, 1, "#b8a890"); rect(x + dir * 2, y - 1, 1, 1, "#ff9a7a");
    rect(x - 1, y + 1, 1, 1, "#d8d0c0"); rect(x + 1, y, 1, 1, "#d8d0c0");
    if (up) { rect(x - 5, y - 3, 3, 1, "#3a2a22"); rect(x + 3, y - 3, 3, 1, "#3a2a22"); rect(x - 3, y - 2, 2, 1, "#3a2a22"); rect(x + 2, y - 2, 2, 1, "#3a2a22"); }
    else { rect(x - 5, y + 2, 3, 1, "#3a2a22"); rect(x + 3, y + 2, 3, 1, "#3a2a22"); rect(x - 3, y + 1, 2, 1, "#3a2a22"); rect(x + 2, y + 1, 2, 1, "#3a2a22"); }
  }
  function drawMechG(cx: number, cy: number): void {
    const L = LV[STAGES[stageI].id]; if (!L) return;
    if (L.m === "cascada") drawCurtain(cx, cy);
    const t0x = Math.floor(cx / TS), t0y = Math.floor(cy / TS);
    for (let ty = t0y; ty < t0y + 13; ty++) for (let tx2 = t0x; tx2 < t0x + 22; tx2++) {
      if (tx2 < 0 || ty < 0 || tx2 >= MW || ty >= MH) continue;
      const i = ty * MW + tx2, t = M[i], x = tx2 * TS - cx, y = ty * TS - cy;
      if (t === 8) { for (let k = 0; k < 2; k++) { const ph = (sT * 34 + k * 8 + tx2 * 5) % 16; rect(x + ((tx2 * 5 + k * 7) % 12) + 1, y + ph, 2, 3, "rgba(210,235,245,0.35)"); } }
      else if (t === 11) {
        if (slabS[i] > 0) { rect(x + 1, y + 1, 14, 14, lc.mech === "cascada" ? "#2a5866" : "#070505"); rect(x + 1, y + 1, 14, 2, lc.mech === "cascada" ? "#3a7088" : "#1e1a16"); if (slabS[i] < 0.6 && Math.floor(sT * 10) % 2) rect(x + 1, y + 1, 14, 14, "rgba(120,110,100,0.35)"); }
        else if (slabT[i] > 0) { const k = slabT[i] / 0.7, j = k > 0.5 ? R0(rnd(-1, 1)) : 0; g.strokeStyle = `rgba(20,10,6,${0.5 + k * 0.5})`; g.lineWidth = 1; g.beginPath(); g.moveTo(x + 3 + j, y + 3); g.lineTo(x + 8 + j, y + 8); g.lineTo(x + 12 + j, y + 5); if (k > 0.4) { g.moveTo(x + 8 + j, y + 8); g.lineTo(x + 6 + j, y + 13); } g.stroke(); }
      }
    }
    for (const lg of logs) {
      const x = lg.x - cx, y = lg.y - cy; if (y < -40 || y > H + 10 || x < -20 || x > W + 20) continue;
      g.fillStyle = "rgba(0,20,30,0.35)"; ell(x + 1, y + lg.h / 2 + 2, 7, lg.h / 2);
      if (lg.c) { g.fillStyle = "#5a3418"; tri(x - 5, y + 6, x + 5, y + 6, x, y); tri(x - 5, y + lg.h - 6, x + 5, y + lg.h - 6, x, y + lg.h); rect(x - 5, y + 6, 10, lg.h - 12, "#5a3418"); rect(x - 3, y + 7, 6, lg.h - 14, "#2e1a0c"); rect(x - 3, y + lg.h / 2, 6, 2, "#7a4a22"); }
      else { rect(x - 6, y, 12, lg.h, "#6a4424"); rect(x - 6, y, 3, lg.h, "#8a5a30"); for (let k = 5; k < lg.h - 2; k += 7) rect(x - 4, y + k, 9, 1, "#4a2c14"); rect(x - 6, y, 12, 3, "#a8804a"); rect(x - 4, y + 1, 8, 1, "#6a4424"); }
    }
    for (const c of cages) {
      const x = c.x - cx, y = c.y - cy; if (x < -40 || x > W + 40 || y < -40 || y > H + 40) continue;
      const closed = c.cd > 4.2, k = closed ? 1 : c.t / 1.4, hgt = closed ? 18 : 2 + k * 10, col = closed ? "#3a2414" : k > 0.5 ? (Math.floor(sT * 12) % 2 ? "#c03020" : "#6a3a1a") : "#6a4a2a";
      g.strokeStyle = `rgba(255,80,40,${0.25 + k * 0.4})`; g.lineWidth = 1; g.beginPath(); g.ellipse(x, y, 22, 13, 0, 0, 6.283); g.stroke();
      for (let i = 0; i < 14; i++) { const a = (i * 6.283) / 14, sx2 = x + Math.cos(a) * 22, sy2 = y + Math.sin(a) * 13; rect(sx2 - 1, sy2 - hgt, 2, hgt, col); }
      if (closed) { g.strokeStyle = "#3a2414"; g.lineWidth = 2; g.beginPath(); g.ellipse(x, y - 18, 22, 13, 0, 0, 6.283); g.stroke(); }
    }
    if (L.m === "pantano") for (const p of isl) {
      const x = p[0] - cx, y = p[1] - cy; if (x < -30 || x > W + 30 || y < -30 || y > H + 30) continue;
      rect(x - 6, y - 3, 12, 4, "#5a4020"); rect(x - 5, y - 4, 10, 1, "#7a5a30"); bird(x, y - 9, "hoacin", 0, x > P.x - cx, 1);
    }
    if (pIsl) { g.strokeStyle = `rgba(160,210,90,${0.3 + Math.sin(sT * 4) * 0.15})`; g.lineWidth = 1; g.beginPath(); g.ellipse(P.x - cx, P.y - cy, 90, 54, 0, 0, 6.283); g.stroke(); }
  }
  function chsBody(cx: number, cy: number): void {
    if (lc.mech !== "caza" || scene !== "top") return;
    const a = (chs.on ? 1 : clamp(chs.t / 3.5, 0, 1) * 0.6) * 0.72, hx = chs.x - cx, hy = chs.y - cy;
    if (hx > -40 && hx < W + 40 && hy > -60 && hy < H + 40) {
      g.globalAlpha = a; g.fillStyle = "rgba(20,0,20,0.45)"; ell(hx, hy, 18, 6);
      g.fillStyle = "#0c0614"; ell(hx, hy - 18, 14, 18); ell(hx, hy - 36, 10, 9); tri(hx - 9, hy - 40, hx - 5, hy - 42, hx - 12, hy - 52); tri(hx + 9, hy - 40, hx + 5, hy - 42, hx + 12, hy - 52);
      for (let i = 0; i < 5; i++) rect(hx - 12 + i * 6, hy - 4 + Math.sin(sT * 8 + i) * 2, 3, 6, "#0c0614");
      g.globalAlpha = Math.min(1, a / 0.72); rect(hx - 6, hy - 38, 4, 2, "#ff2a1a"); rect(hx + 2, hy - 38, 4, 2, "#ff2a1a"); rect(hx - 5, hy - 38, 1, 1, "#ffe0c0"); rect(hx + 3, hy - 38, 1, 1, "#ffe0c0");
      g.globalAlpha = 1;
    }
  }
  function drawMechT(cx: number, cy: number): void {
    if (lc.mech !== "caza" || scene !== "top") return;
    const hx = chs.x - cx, hy = chs.y - cy;
    if (chs.on) {
      const d = Math.hypot(chs.x - P.x, chs.y - P.y);
      if (d < 110) { g.fillStyle = `rgba(110,0,10,${(1 - d / 110) * (0.22 + Math.sin(sT * 8) * 0.06)})`; g.fillRect(0, 0, W, H); }
      if (hx < 0 || hx > W || hy - 20 < 0 || hy > H) { const e = edgeP(hx, hy - 20); g.save(); g.translate(e[0], e[1]); g.rotate(Math.atan2(hy - 20 - H / 2, hx - W / 2)); g.fillStyle = "#ff3a2a"; tri(7, 0, -4, -5, -4, 5); g.restore(); }
    }
  }
  function drawMechD(cx: number, cy: number): void {
    if (lc.mech !== "cueva") return;
    for (const e of ents) { const x = e.x - cx, y = e.y - cy; if (x < -10 || x > W + 10 || y < -30 || y > H + 10 || Math.hypot(e.x - P.x, e.y - P.y) < 50 || Math.floor(e.t * 1.3) % 5 === 4) continue; const ey = e.k === "murci" ? y - 15 + Math.sin(e.t * 6) * 2 : y - 10; rect(x - 3, ey, 2, 1, "#ff3a2a"); rect(x + 1, ey, 2, 1, "#ff3a2a"); }
    for (const f of ffs) { const x = f.x - cx, y = f.y - cy - 8, a = clamp(Math.min(f.t / 0.3, (2.8 - f.t) / 0.5), 0, 1) * (0.6 + Math.sin(f.t * 12 + f.k) * 0.4); g.globalAlpha = a * 0.35; g.fillStyle = "#7affd8"; ell(x, y, 3, 3); g.globalAlpha = a; rect(x, y, 1, 1, "#d8fff4"); }
    for (const f of cfun) {
      const x = f.x - cx, y = f.y - cy; if (x < -20 || x > W + 20 || y < -20 || y > H + 20) continue;
      const pl = 0.6 + Math.sin(sT * 2.2 + f.x * 0.37) * 0.4;
      g.globalAlpha = 0.16 * pl; g.fillStyle = f.k === 2 ? "#c8ff70" : "#5af0d8"; ell(x, y, 10, 6); g.globalAlpha = 0.34 * pl; ell(x, y, 5, 3); g.globalAlpha = 1; rect(x - 1, y - 1, 1, 1, "#e8fff8");
    }
    { const sk = LV.b2.r[2], sx = sk[0] * TS + 8 - cx, sy = sk[1] * TS + 8 - cy; if (sx > -90 && sx < W + 90 && sy > -90 && sy < H + 120) { g.fillStyle = "rgba(255,244,190,0.07)"; tri(sx - 10, sy - 140, sx + 10, sy - 140, sx + 34, sy); tri(sx - 10, sy - 140, sx - 34, sy, sx + 34, sy); g.fillStyle = "rgba(255,244,190,0.10)"; ell(sx, sy, 34, 15); for (let i = 0; i < 6; i++) rect(sx - 18 + ((i * 17 + sT * 6) % 36), sy - 70 + ((i * 29 + sT * 14) % 70), 1, 1, "rgba(255,250,210,0.6)"); } }
    for (let i = 0; i < 4; i++) {
      const per = 15 + i * 3.7, ph = ((sT + i * 5.3) % per) / per; if (ph > 0.55) continue;
      const k = ph / 0.55, dir = i % 2 ? 1 : -1, gx = dir > 0 ? -16 + k * (W + 32) : W + 16 - k * (W + 32), gy = 24 + i * 22 + Math.sin(k * 14 + i) * 5;
      drawGuacharo(gx, gy, Math.sin(sT * 16 + i * 2) > 0, dir);
    }
    g.globalAlpha = 1;
    const fx = P.x - cx + (P.fx < 0 ? -7 : 7), fy = P.y - cy - 22; rect(fx - 1, fy + 2, 2, 6, "#5a3418"); g.fillStyle = "#ffb21a"; ell(fx, fy, 2.5 + Math.sin(sT * 20) * 0.5, 3.5); g.fillStyle = "#fff6c8"; ell(fx, fy + 1, 1, 1.5);
  }
  function drawZone(): void { if (zoneT > 0 && zoneS) { g.globalAlpha = clamp(zoneT / 0.5, 0, 1); tx("· " + zoneS + " ·", W / 2, bannerT > 0 ? (bigT > 0 ? 50 : 40) : 17, "#d8f0c0", 8, 1); g.globalAlpha = 1; } }
  function drawJaula(x: number, y: number, done: boolean): void {
    g.fillStyle = "rgba(0,0,0,0.3)"; ell(x, y, 10, 3);
    const c = done ? "#4a3018" : "#7a5228";
    if (!done) bird(x, y - 9, "perico", sT * 3, false, 1);
    rect(x - 9, y - 2, 18, 2, c);
    if (done) { rect(x - 9, y - 6, 2, 4, c); rect(x + 7, y - 7, 2, 5, c); rect(x - 2, y - 4, 2, 2, c); return; }
    rect(x - 9, y - 20, 18, 2, c); for (let i = -8; i <= 8; i += 4) rect(x + i, y - 19, 1, 17, c); rect(x - 1, y - 24, 2, 4, c);
  }
  function repaint(ids: number[]): void { for (const i of ids) paintT(i % MW, Math.floor(i / MW), false); }
  function hitSw(): void {
    if (!sw || sw.on) return; sw.on = true;
    for (const i of secG) M[i] = secOpen; repaint(secG.concat([sw.i]));
    burst(sw.x, sw.y - 8, 16, "#7cff7a", 80); tone(660, 0.15, "triangle", 0.05, 0); tone(990, 0.3, "triangle", 0.05, 0, 0.12); shake = 3;
    say("¡Le diste al ojo de piedra! Las espinas del paso secreto se abrieron", 3);
  }
  function openShortcut(): void {
    for (const i of scG) M[i] = scOpen; repaint(scG);
    for (const i of scG) burst((i % MW) * TS + 8, Math.floor(i / MW) * TS + 8, 3, "#c9a060", 50);
    tone(220, 0.3, "square", 0.04, -80); thud(0.07); shake = 5;
    say(lc.mech === "rio" ? "¡Bajaste el puente! Ahora hay un atajo de vuelta" : lc.mech === "ceibo" ? "¡Soltaste la liana! Ahora hay un atajo hacia abajo" : "¡Atajo abierto! Un camino de vuelta más corto", 3);
  }
  // arena: al entrar, la sala se cierra con espinas hasta vencer a todos (con aviso rojo antes de cada aparición)
  function updArena(dt: number): void {
    const a = arena;
    if (a.st === 0 && Math.hypot(P.x - a.x, P.y - a.y) < (a.r - 0.8) * TS) {
      a.st = 1; a.tiles = []; a.orig = [];
      const cx = Math.floor(a.x / TS), cy = Math.floor(a.y / TS), rr = Math.ceil(a.r + 2);
      for (let y = cy - rr; y <= cy + rr; y++) for (let x = cx - rr; x <= cx + rr; x++) {
        if (x < 2 || y < 2 || x >= MW - 2 || y >= MH - 2) continue; const i = y * MW + x, t = M[i], d = Math.hypot(x - cx, y - cy);
        if (d > a.r + 0.3 && d <= a.r + 1.6 && !solidT(t) && t !== 8 && t !== 9) { a.tiles.push(i); a.orig.push(t); M[i] = 14; }
      }
      repaint(a.tiles);
      const n = STAGES[stageI].id === "b1" ? 2 : 3 + reg; for (let k = 0; k < n; k++) { const ang = (k * 6.283) / n + 0.4, d = (a.r - 1.2) * TS; a.pend.push({ x: a.x + Math.cos(ang) * d, y: a.y + Math.sin(ang) * d * 0.8, t: 0.9 + k * 0.35 }); tels.push({ x: a.x + Math.cos(ang) * d, y: a.y + Math.sin(ang) * d * 0.8, r: 16, t: 0, max: 0.9 + k * 0.35, a: 0, len: 0 }); }
      shake = 6; noise(0.5, 300, 1, 0.06); tone(110, 0.6, "sawtooth", 0.05, 60);
      say("¡Emboscada! Las espinas cerraron la zona: vence a todos para salir", 3);
    }
    if (a.st !== 1) return;
    for (const p of a.pend) { p.t -= dt; if (p.t <= 0) { const e = mkEnt(pick(lc.mix.filter((k: EK) => k !== "espinero")), p.x, p.y); a.wave.push(e); ents.push(e); burst(p.x, p.y - 6, 12, "#2a1040", 60); } }
    a.pend = a.pend.filter((p: { t: number }) => p.t > 0);
    if (lc.mech === "caza") chs.st = Math.max(chs.st, 0.2);
    if (!a.pend.length && a.wave.every((e: Ent) => e.dead)) {
      a.st = 2; a.tiles.forEach((i: number, k: number) => { M[i] = a.orig[k]; }); repaint(a.tiles);
      gainExp(20); picks.push({ x: a.x, y: a.y, t: 0 }); burst(a.x, a.y - 8, 20, "#ffd21a", 90); tone(523, 0.2, "triangle", 0.05, 0); tone(784, 0.3, "triangle", 0.05, 0, 0.12);
      say("¡Zona despejada! Las espinas se retiran", 2.6);
    }
  }
  function drawAmb(): void {
    const m = lc.mech; if (!m) return;
    if (m === "rio") { g.fillStyle = "rgba(60,120,170,0.07)"; g.fillRect(0, 0, W, H); for (let i = 0; i < 10; i++) { g.fillStyle = "rgba(220,240,255,0.06)"; ell(((i * 67 + sT * 8) % (W + 60)) - 30, (i * 41) % H, 24, 5); } }
    else if (m === "ceibo") { g.fillStyle = "rgba(120,160,60,0.05)"; g.fillRect(0, 0, W, H); for (let i = 0; i < 14; i++) rect((i * 53 + Math.sin(sT + i) * 20 + 40) % W, ((sT * (18 + (i % 5) * 4) + i * 37) % (H + 20)) - 10, 2, 1, i % 2 ? "#6a9a3a" : "#a8c050"); }
    else if (m === "pantano") { g.fillStyle = "rgba(90,90,30,0.08)"; g.fillRect(0, 0, W, H); for (let i = 0; i < 16; i++) rect((i * 47 + Math.sin(sT * 3 + i) * 6 + 20) % W, (i * 29 + Math.cos(sT * 2.3 + i) * 5 + 20) % H, 1, 1, "#20200a"); }
    else if (m === "trampas") { g.fillStyle = "rgba(70,60,90,0.08)"; g.fillRect(0, 0, W, H); for (let i = 0; i < 18; i++) rect((i * 61 + sT * 5) % W, (i * 23 + Math.sin(sT + i) * 8 + 20) % H, 1, 1, "rgba(220,210,190,0.5)"); }
    else if (m === "cueva") { g.fillStyle = "rgba(40,80,100,0.06)"; g.fillRect(0, 0, W, H); for (let i = 0; i < 14; i++) rect((i * 71 + sT * (3 + (i % 3))) % W, (i * 37 + Math.sin(sT * 0.7 + i) * 6 + 10) % H, 1, 1, "rgba(200,220,230,0.35)"); }
    else if (m === "cascada") { g.fillStyle = "rgba(170,205,225,0.06)"; g.fillRect(0, 0, W, H); for (let i = 0; i < 24; i++) rect((i * 37 + sT * 40) % W, (i * 53 + sT * 220) % H, 1, 4, "rgba(190,215,235,0.3)"); if (sT % 9 < 0.1) { g.fillStyle = "rgba(230,240,255,0.2)"; g.fillRect(0, 0, W, H); } }
    else if (m === "puente" || m === "dash" || m === "embosc" || m === "corteza") { for (let i = 0; i < 12; i++) { const x = R0((i * 53 + Math.sin(sT * 0.8 + i) * 18 + 40) % W), y = R0(((sT * (10 + (i % 4) * 3) + i * 37) % (H + 20)) - 10), fl = Math.sin(sT * 2.2 + i) > 0, c = i % 3 === 0 ? "#c8a040" : i % 3 === 1 ? "#6aa83a" : "#4a8a30"; if (fl) { rect(x, y, 4, 2, c); rect(x + 1, y + 1, 2, 1, "#2a4a1a"); } else { rect(x + 1, y - 1, 2, 4, c); rect(x + 1, y, 1, 2, "#2a4a1a"); } } }
    else if (m === "derrumbe" || m === "mega") { for (let i = 0; i < 14; i++) rect(R0((i * 61 + sT * 6) % W), R0((i * 29 + Math.sin(sT * 0.9 + i) * 10 + 20) % H), 1, 1, "rgba(200,170,120,0.45)"); }
    else if (m === "caza") { for (let i = 0; i < 40; i++) rect((i * 37 + sT * 60) % W, (i * 53 + sT * 260) % H, 1, 5, "rgba(170,190,220,0.35)"); if (sT % 7 < 0.12) { g.fillStyle = "rgba(230,240,255,0.25)"; g.fillRect(0, 0, W, H); } }
  }
  function drawMech2(cx: number, cy: number): void {
    if (sw) { const x = sw.x - cx, y = sw.y - cy; if (x > -20 && x < W + 20 && y > -30 && y < H + 20) { g.fillStyle = sw.on ? "#7cff7a" : `rgba(255,${60 + Math.sin(sT * 6) * 40},40,1)`; ell(x, y, 3, 2.5); rect(x - 1, y - 1, 2, 2, sw.on ? "#e8ffe0" : "#2a0606"); if (!sw.on && Math.hypot(sw.x - P.x, sw.y - P.y) < 90) { g.strokeStyle = `rgba(255,200,80,${0.4 + Math.sin(sT * 6) * 0.3})`; g.lineWidth = 1; g.beginPath(); g.arc(x, y, 7 + Math.sin(sT * 6) * 1.5, 0, 6.283); g.stroke(); } } }
  }
  function drawTop(): void {
    const sx = shake ? R0(rnd(-shake, shake)) : 0, sy = shake ? R0(rnd(-shake, shake)) : 0;
    const cx = R0(camX) - sx, cy = R0(camY) - sy; const ocx = camX, ocy = camY; camX = cx; camY = cy;
    g.fillStyle = "#000"; g.fillRect(0, 0, W, H);
    g.drawImage(mapC, -cx, -cy);
    // agua animada
    const t0x = Math.floor(cx / TS), t0y = Math.floor(cy / TS);
    for (let ty = t0y; ty < t0y + 13; ty++) for (let tx2 = t0x; tx2 < t0x + 22; tx2++) if (tx2 >= 0 && ty >= 0 && tx2 < MW && ty < MH && M[ty * MW + tx2] === 2) { const ph = (sT * 12 + tx2 * 5 + ty * 3) % 16; rect(tx2 * TS - cx + ph, ty * TS - cy + ((tx2 + ty) % 3) * 5 + 3, 3, 1, reg ? "rgba(160,200,210,0.35)" : "rgba(220,180,110,0.3)"); }
    drawMechG(cx, cy); drawMech2(cx, cy); if (rks.length) drawRks(cx, cy); drawNewG(cx, cy);
    // salida
    if (exitOpen) { const ex = exitX - cx, ey = exitY - cy; g.fillStyle = `rgba(255,220,120,${0.25 + Math.sin(sT * 4) * 0.1})`; ell(ex, ey, 14, 7); g.strokeStyle = "#ffd21a"; g.lineWidth = 1; g.beginPath(); g.ellipse(ex, ey, 11 + Math.sin(sT * 4) * 2, 5, 0, 0, 6.283); g.stroke(); tx("Salida", ex, ey - 20, "#ffd27a", 8, 1); }
    // telegráfos
    for (const t of tels) {
      if (t.max < 0) { const k = t.t / -t.max; g.strokeStyle = `rgba(255,240,180,${1 - k})`; g.lineWidth = 2; g.beginPath(); g.ellipse(t.x - cx, t.y - cy, t.r * k + 2, (t.r * k + 2) * 0.6, 0, 0, 6.283); g.stroke(); continue; }
      const p = 0.3 + 0.3 * Math.sin(t.t * 25);
      if (t.len) { g.save(); g.translate(t.x - cx, t.y - cy - 6); g.rotate(t.a); g.fillStyle = `rgba(255,40,30,${p})`; g.fillRect(0, -7, t.len * Math.min(1, t.t / t.max + 0.3), 14); g.restore(); }
      else { g.strokeStyle = `rgba(255,60,30,${p + 0.3})`; g.lineWidth = 1; for (let i = 0; i < 12; i++) { const a = (i * 6.283) / 12; g.beginPath(); g.moveTo(t.x - cx + Math.cos(a) * 10, t.y - cy - 8 + Math.sin(a) * 8); g.lineTo(t.x - cx + Math.cos(a) * (10 + t.r * (t.t / t.max)), t.y - cy - 8 + Math.sin(a) * (8 + t.r * 0.7 * (t.t / t.max))); g.stroke(); } }
    }
    for (const f of feas) if (!f.done) { const fx = f.x - cx, fy = f.y - cy; g.fillStyle = `rgba(255,240,180,${0.25 + Math.sin(sT * 3 + f.x) * 0.1})`; ell(fx, fy - 4, 9, 7); featherIco(fx, fy - 6 + Math.sin(sT * 3) * 1.5 - f.prog * 4, f.sp, -0.6 + Math.sin(sT * 2) * 0.15 + (f.prog > 0 ? rnd(-0.2, 0.2) : 0)); if (f.prog > 0) { g.strokeStyle = "#fff6c8"; g.lineWidth = 2; g.beginPath(); g.arc(fx, fy - 26, 5, -1.57, -1.57 + 6.283 * f.prog); g.stroke(); } }
    for (const p of picks) { const px = p.x - cx, py = p.y - cy + Math.sin(sT * 4 + p.x) * 1; rect(px - 2, py - 4, 4, 4, "#d8401c"); rect(px - 1, py - 5, 2, 1, "#3a7a30"); }
    const list: { y: number; d: () => void }[] = [];
    for (const e of ents) list.push({ y: e.y, d: () => { const ox = e.x, oy = e.y; e.x -= cx; e.y -= cy; drawEnt(e); e.x = ox; e.y = oy; } });
    list.push({ y: P.y, d: drawPlayerTop });
    for (const n of npcs) list.push({ y: n.y, d: () => { const nx = n.x - cx, ny = n.y - cy; if (n.k === "garza") bird(nx, ny - 8, "garza", 0, true, 1); else if (n.k === "paloma") doveBig(nx, ny - 16, sT, true, true); else if (n.k === "palanca") { rect(nx - 4, ny - 2, 8, 3, "#4a4844"); g.save(); g.translate(nx, ny - 2); g.rotate(n.done ? 0.9 : -0.9); rect(-1, -12, 2, 12, "#7a5228"); rect(-2, -14, 4, 3, "#b5201c"); g.restore(); } else if (n.k === "jaula") drawJaula(nx, ny, n.done); else if (n.k === "cofre") { if (chestSeen) { if (!n.done) { g.fillStyle = `rgba(255,230,140,${0.2 + Math.sin(sT * 4) * 0.1})`; ell(nx, ny - 4, 12, 8); } rect(nx - 7, ny - 9, 14, 9, n.done ? "#4a3018" : "#7a4a1e"); rect(nx - 7, ny - 9, 14, 2, "#a8702a"); rect(nx - 1, ny - 6, 2, 3, "#ffd21a"); } return; } else { rect(nx - 9, ny - 8, 18, 8, "#5a5a58"); rect(nx - 6, ny - 20, 12, 12, "#6a6a66"); rect(nx - 4, ny - 18, 8, 2, "#b5201c"); rect(nx - 4, ny - 14, 8, 1, "#ffd21a"); g.fillStyle = `rgba(90,232,208,${0.25 + Math.sin(sT * 2) * 0.1})`; ell(nx, ny - 26, 6, 8); } if (!n.done) tx("!", nx, ny - 40 + Math.sin(sT * 5) * 2, "#ffd21a", 9, 1); } });
    list.sort((a: { y: number }, b: { y: number }) => a.y - b.y);
    chsBody(cx, cy);
    for (const it of list) it.d();
    if (STAGES[stageI].id === "tut" && tutStep < 6) bird(doveX - cx, doveY - cy + Math.sin(sT * 3) * 2, "paloma", sT * 10, doveX < P.x, 1);
    for (const b of fols) bird(b.x - cx, b.y - cy, b.sp, b.fl, (b.tg ? b.tg.x : P.x) < b.x, 1);
    for (const f of flys) bird(f.x - cx, f.y - cy, f.k, sT * 18, f.vx < 0, 1);
    if (P.sh3 > 0) for (let k = 0; k < P.sh3; k++) { const a = P.orbA * 0.6 + (k * 6.283) / P.sh3; featherIco(P.x - cx + Math.cos(a) * 12, P.y - 12 - cy + Math.sin(a) * 8, "guacamayo", a); }
    for (const p of projs) { const px = p.x - cx, py = p.y - cy; if (p.foe) { foeShot(px, py, p.vx, p.vy); } else { g.save(); g.translate(px, py); g.rotate(Math.atan2(p.vy, p.vx)); rect(-5, 0, 7, 1, "#e8dcc0"); rect(2, -1, 2, 2, R.poison ? "#8cff5a" : "#c04a3a"); g.restore(); } }
    for (const p of parts) { g.globalAlpha = clamp(p.life / p.max, 0, 1); rect(p.x - cx, p.y - cy, p.s, p.s, p.c); } g.globalAlpha = 1;
    // copas de árboles (encima de los personajes)
    let etsaHid = false;
    for (const c of cans) {
      const x = c.x - cx, y = c.y - cy; if (x < -30 || y < -30 || x > W + 30 || y > H + 30) continue;
      const under = Math.abs(P.x - c.x) < 22 && P.y > c.y - 28 && P.y - 26 < c.y + 8; if (under) etsaHid = true;
      g.globalAlpha = under ? 0.35 : 1;
      if (c.palm) drawPalm(x, y - 8, harvested.indexOf(c.id) < 0 && (c.id !== tutPalmId || (tutStep === 5 && !tutPicked))); else g.drawImage(canSpr[reg][c.v], R0(x - 18), R0(y - 26));
      g.globalAlpha = 1;
    }
    if (lc.mech === "caza" && Math.hypot(chs.x - P.x, chs.y - P.y) < 30) etsaHid = true;
    if (etsaHid) { g.globalAlpha = 0.55; drawPlayerTop(); g.globalAlpha = 1; g.strokeStyle = "rgba(255,246,200,0.55)"; g.lineWidth = 1; g.beginPath(); g.ellipse(R0(P.x - cx), R0(P.y - cy) - 12, 8, 15, 0, 0, 6.283); g.stroke(); }
    if (lc.mech === "cascada") drawCurtainOver(cx, cy);
    drawAmb(); drawMechT(cx, cy); drawNewT(cx, cy);
    // oscuridad / niebla
    if (lc.dark > 0) {
      lg.globalCompositeOperation = "source-over"; lg.clearRect(0, 0, W, H); lg.fillStyle = `rgba(4,6,12,${lc.dark})`; lg.fillRect(0, 0, W, H);
      lg.globalCompositeOperation = "destination-out";
      const hole = (x: number, y: number, r: number): void => { const gr = lg.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, "rgba(0,0,0,1)"); gr.addColorStop(1, "rgba(0,0,0,0)"); lg.fillStyle = gr; lg.fillRect(x - r, y - r, r * 2, r * 2); };
      hole(P.x - cx, P.y - 12 - cy, lc.mech === "cueva" ? 74 + Math.sin(sT * 9) * 2 + Math.sin(sT * 23) : 80); if (lc.mech === "cueva") { for (const f of ffs) hole(f.x - cx, f.y - cy - 8, 12); for (const f of cfun) if (Math.abs(f.x - cx - W / 2) < W / 2 + 30 && Math.abs(f.y - cy - H / 2) < H / 2 + 30) hole(f.x - cx, f.y - cy, 24); const sk = LV.b2.r[2]; hole(sk[0] * TS + 8 - cx, sk[1] * TS + 8 - cy, 70); } for (const f of feas) if (!f.done) hole(f.x - cx, f.y - cy, 30); if (exitOpen) hole(exitX - cx, exitY - cy, 36); for (const b of fols) hole(b.x - cx, b.y - cy, 18);
      g.drawImage(lightC, 0, 0);
      drawMechD(cx, cy);
    }
    if (reg === 1) { for (let i = 0; i < 4; i++) { g.fillStyle = "rgba(200,220,230,0.05)"; g.fillRect(0, ((i * 50 + sT * 6) % 220) - 20, W, 14 + i * 3); } }
    for (const f of flos) { g.globalAlpha = clamp(f.t / 0.4, 0, 1); tx(f.s, f.x - cx, f.y - cy, f.c, 8, 1); } g.globalAlpha = 1;
    if (hurtFl > 0) { g.fillStyle = `rgba(255,30,30,${hurtFl * 0.5})`; g.fillRect(0, 0, W, H); }
    drawZone();
    // indicaciones contextuales
    if (ov === "") {
      const px = P.x - cx, py = P.y - cy; let hint = "";
      let hb = "e";
      for (const n of npcs) if (!n.done && Math.hypot(n.x - P.x, n.y - P.y) < 26) { if (n.k === "cofre" || n.k === "jaula" || n.k === "palanca") hb = "f"; else hb = "e"; hint = n.k === "cofre" ? T("F: abrir cofre", "Toca Abrir: abrir cofre") : n.k === "jaula" ? T("F: abrir la jaula", "Toca Abrir: abrir la jaula") : n.k === "palanca" ? T("F: mover la palanca", "Toca Abrir: mover la palanca") : T("E: hablar", "Toca Hablar"); }
      if (!hint && cageG && !cageG.open && bossDead && Math.hypot(cageG.x - P.x, cageG.y - P.y) < 40) { hint = T("F: abrir la jaula", "Toca Abrir: abrir la jaula"); hb = "f"; }
      if (!hint) for (const f of feas) if (!f.done && Math.hypot(f.x - P.x, f.y - P.y) < 14) { hint = P.blow ? "Soplando..." : T("Mantén R: revivir ave", "Mantén Revivir"); hb = "rv"; }
      if (!hint) for (const c of cans) if (c.palm && c.id !== tutPalmId && harvested.indexOf(c.id) < 0 && Math.hypot(c.x - P.x, c.y + 12 - P.y) < 22) { hint = T("G: cosechar chontaduro", "Toca Cosechar: chontaduro"); hb = "g"; }
      let swH = false; if (!hint && sw && !sw.on && arena.st !== 1 && Math.hypot(sw.x - P.x, sw.y - P.y) < 80) { hint = T("Dispara al ojo de piedra (clic o J)", "Toca Atacar mirando al ojo de piedra"); swH = true; }
      if (hint) { tx(hint, px, py - 44, "#fff6c8", 8, 1); if (touchOn && hint !== "Soplando..." && !swH && (hlT <= 0 || hlB === hb)) { hlB = hb; hlT = Math.max(hlT, 0.2); } }
      // flecha al objetivo
      let tg: number[] | null = null;
      if (STAGES[stageI].id === "tut") tg = [doveX, doveY]; else if (exitOpen) tg = [exitX, exitY]; else { let bd = 1e9; for (const f of feas) if (!f.done) { const d = Math.hypot(f.x - P.x, f.y - P.y); if (d < bd) { bd = d; tg = [f.x, f.y]; } } }
      if (tg) { const tx3 = tg[0] - cx, ty3 = tg[1] - cy; if (tx3 < 8 || ty3 < 8 || tx3 > W - 8 || ty3 > H - 8) { const a = Math.atan2(ty3 - H / 2, tx3 - W / 2), e2 = edgeP(tx3, ty3), ax = e2[0], ay = e2[1]; g.save(); g.translate(ax, ay); g.rotate(a); g.fillStyle = "#fff6c8"; tri(6, 0, -4, -4, -4, 4); g.restore(); } }
    }
    // Intervención Divina: la paloma revela plumas, el cofre y un atajo
    if (P.pal > 0) {
      const m = Math.min(clamp((P.palMax - P.pal) / 0.8, 0, 1), clamp(P.pal / 0.8, 0, 1));
      for (let i = 0; i < trail.length; i++) { const p = trail[i]; g.fillStyle = `rgba(255,246,200,${0.3 + 0.3 * Math.sin(sT * 6 - i * 0.6)})`; ell(p[0] - cx, p[1] - cy, 3, 2); }
      const arrow = (x: number, y: number, c: string): void => { const tx3 = x - cx, ty3 = y - cy; g.fillStyle = c; if (tx3 >= 8 && ty3 >= 8 && tx3 <= W - 8 && ty3 <= H - 8) { const b2 = Math.sin(sT * 6) * 2; tri(tx3 - 4, ty3 - 34 + b2, tx3 + 4, ty3 - 34 + b2, tx3, ty3 - 28 + b2); return; } const a = Math.atan2(ty3 - H / 2, tx3 - W / 2), e2 = edgeP(tx3, ty3); g.save(); g.translate(e2[0], e2[1]); g.rotate(a); tri(7, 0, -4, -5, -4, 5); g.restore(); };
      for (const f of feas) if (!f.done) arrow(f.x, f.y, "#ffd21a");
      for (const n of npcs) if ((n.k === "cofre" || n.k === "jaula") && !n.done) arrow(n.x, n.y, "#5ae8d0"); if (sw && !sw.on) arrow(sw.x, sw.y, "#ff8a4a");
      bird(P.x - cx + 16 - 150 * (1 - m), P.y - cy - 44 - 50 * (1 - m) + Math.sin(sT * 3) * 2, "paloma", sT * 10, false, 2);
    }
    camX = ocx; camY = ocy;
  }

  function drawSide(): void {
    const sx = shake ? R0(rnd(-shake, shake)) : 0, sy = shake ? R0(rnd(-shake, shake)) : 0;
    g.save(); g.translate(sx, sy);
    scenery(SC(0.6, 0.15, 0, 0, false, 3, false), 0);
    if (Math.sin(sT * 0.9) > 0.995) { g.fillStyle = "rgba(255,255,255,0.25)"; g.fillRect(0, 0, W, H); }
    rect(0, GR, W, 20, "#2a1c10"); rect(0, GR, W, 2, "#245028"); seed = 44; for (let x = 0; x < W; x += 5) rect(x, GR - 2 - sr() * 3, 2, 4, sr() < 0.5 ? "#2a6a30" : "#1e4a24");
    for (const p of PLAT) { rect(p.x, p.y, p.w, 4, "#5a3a20"); rect(p.x, p.y, p.w, 1, "#7a542c"); for (let i = 0; i < p.w; i += 6) rect(p.x + i + 1, p.y - 3, 4, 3, "#3a6a30"); }
    // telegráfos
    if (iw.st === "wind" && iw.atk === "slam") { g.fillStyle = `rgba(255,60,30,${0.2 + 0.3 * (iw.t / iw.dur)})`; g.fillRect(0, GR - 6, iwFoot() - 50, 6); }
    if (iw.st === "wind" && iw.atk === "sweep") { g.fillStyle = `rgba(255,220,60,${0.2 + 0.2 * Math.sin(iw.t * 20)})`; g.fillRect(0, GR - 36, 210, 36); tx("¡A LA RAMA ALTA O DASH!", 105, GR - 50, "#ffe58a", 8, 1); }
    if (iw.st === "wind" && iw.atk === "inhale") tx("¡ALIENTO! Aléjate", 105, 40, "#ffe58a", 9, 1);
    if (iw.st === "wind" && iw.atk === "orbs") { tx("¡ESPÍRITUS! Dispárales o usa el Tantar", 105, 40, "#d8c0ff", 9, 1); g.fillStyle = `rgba(150,90,255,${0.25 + 0.25 * Math.sin(iw.t * 18)})`; ell(iwFoot() - 10, GR - 108, 14, 22); }
    for (const m of marks) { const pp = 0.4 + 0.4 * Math.sin(m.t * 20); g.strokeStyle = `rgba(255,80,40,${pp})`; g.lineWidth = 1; g.beginPath(); g.ellipse(m.x, m.y - 1, 7, 2, 0, 0, 6.283); g.stroke(); if (m.max > 0) { g.fillStyle = `rgba(255,60,30,${pp * 0.3})`; g.fillRect(m.x - 1, 0, 2, m.y); } }
    marks = marks.filter((m: { t: number; max: number }) => (m.max > 0 ? true : m.t < -m.max));
    const dead = iw.st === "dead";
    drawIwiaBoss(iwFoot(), GR + (dead ? iw.deadT * 12 : 0), dead ? Math.max(0, 1 - iw.deadT / 3) : 1);
    if (iw.stun > 0) for (let i = 0; i < 4; i++) { const a = sT * 5 + i * 1.6; rect(iwHX() + Math.cos(a) * 26, iwHY() - 28 + Math.sin(a) * 4, 2, 2, "#ffd21a"); }
    for (const s of shocks) { rect(s.x - 7, GR - 12, 14, 12, "#c45a20"); rect(s.x - 7, GR - 12, 14, 2, "#ffd27a"); }
    for (const s of sweeps) { rect(s.x, GR - 34, 46, 30, "#0e0a12"); g.fillStyle = "#c8bca8"; tri(s.x, GR - 30, s.x - 12, GR - 20, s.x, GR - 12); tri(s.x, GR - 16, s.x - 12, GR - 6, s.x, GR - 4); }
    for (const r of rocks) { g.fillStyle = "#5a4030"; ell(r.x, r.y, r.r, r.r * 0.85); rect(r.x - 2, r.y - 3, 3, 2, "#7a5a40"); }
    for (const f of falls) { g.fillStyle = "#4a3a28"; ell(f.x, f.y, 5, 5); }
    for (const o of orbs) { const fl2 = 0.5 + 0.5 * Math.sin(o.t * 12); g.fillStyle = "rgba(40,16,60,0.92)"; ell(o.x, o.y, 6, 6); g.fillStyle = `rgb(255,${Math.round(60 + fl2 * 80)},40)`; ell(o.x, o.y, 2, 2); rect(o.x - 4, o.y + 5, 2, 3, "#2a1040"); rect(o.x + 2, o.y + 5, 2, 3, "#2a1040"); }
    // Etsa lateral
    if (!(P.inv > 0 && P.dash <= 0 && Math.floor(P.inv * 20) % 2 === 0)) {
      const fr = !P.gr ? 2 : Math.abs(P.vx) > 5 ? 1 + (Math.floor(P.anim * 9) % 4) : 0;
      drawEtsa(P.x, P.y, fr, P.fx < 0, hurtFl > 0.2);
      if (P.wpn === 1) { const a = Math.atan2(sideAim()[1], sideAim()[0]), ex = P.slash > 0 ? 8 : 0; g.save(); g.translate(P.x, P.y - 16); g.rotate(a); rect(-4 + ex, -1, 18, 2, "#7a4a24"); rect(14 + ex, -2, 4, 4, "#d8d0c0"); g.restore(); }
      if (P.sh) { g.save(); g.translate(P.x + P.fx * 9, P.y - 15); g.fillStyle = "#5a3418"; ell(0, 0, 3, 9); for (let i = -6; i <= 6; i += 3) rect(-1, i, 2, 1, (i / 3) % 2 ? "#b5201c" : "#111"); g.restore(); }
    }
    if (P.sh3 > 0) for (let k = 0; k < P.sh3; k++) { const a = sT * 3 + (k * 6.283) / P.sh3; featherIco(P.x + Math.cos(a) * 12, P.y - 14 + Math.sin(a) * 8, "guacamayo", a); }
    for (const p of projs) { g.save(); g.translate(p.x, p.y); g.rotate(Math.atan2(p.vy, p.vx)); rect(-5, 0, 7, 1, "#e8dcc0"); rect(2, -1, 2, 2, R.poison ? "#8cff5a" : "#c04a3a"); g.restore(); }
    for (const a of asts) bird(a.x, a.y, a.sp, sT * 18, false, 1);
    if (P.pal > 0) { const m = Math.min(clamp((P.palMax - P.pal) / 0.8, 0, 1), clamp(P.pal / 0.8, 0, 1)); g.fillStyle = `rgba(255,250,230,${0.12 * m})`; g.fillRect(0, 0, W, H); bird(P.x + 16 - 150 * (1 - m), P.y - 50 - 40 * (1 - m) + Math.sin(sT * 3) * 2, "paloma", sT * 10, false, 2); }
    for (const f of flys) bird(f.x, f.y, f.k, sT * 18 + f.x, false, 1);
    if (sunT > 0) { g.fillStyle = `rgba(255,210,120,${0.12 + Math.sin(sT * 20) * 0.05})`; g.fillRect(0, 0, W, H); }
    for (const p of parts) { g.globalAlpha = clamp(p.life / p.max, 0, 1); rect(p.x, p.y, p.s, p.s, p.c); } g.globalAlpha = 1;
    for (const f of flos) { g.globalAlpha = clamp(f.t / 0.4, 0, 1); tx(f.s, f.x, f.y, f.c, 8, 1); } g.globalAlpha = 1;
    if (hurtFl > 0) { g.fillStyle = `rgba(200,0,0,${hurtFl * 0.4})`; g.fillRect(0, 0, W, H); }
    g.restore();
  }

  // ---------- HUD (según el boceto del equipo) ----------
  function slot(x: number, y: number, key: string, frac: number, ico: () => void, on: boolean): void {
    rect(x, y, 14, 14, "#1a120c"); rect(x, y, 14, 1, "#8a5a2a"); rect(x, y + 13, 14, 1, "#8a5a2a"); rect(x, y, 1, 14, "#8a5a2a"); rect(x + 13, y, 1, 14, "#8a5a2a");
    g.save(); g.globalAlpha = on ? 1 : 0.35; ico(); g.restore();
    if (frac > 0) rect(x + 1, y + 1, 12, 12 * clamp(frac, 0, 1), "rgba(0,0,0,0.65)");
    if (!touchOn || /^[0-9]$/.test(key)) tx(key, x + 13, y + 7, "#ffd27a", 8, 2);
  }
  // pelea con Iwia: HUD compacto en la franja bajo el suelo (y > GR), así nunca tapa a Etsa ni los ataques
  function sideStrip(): void {
    const y = GR + 1; frameBox(2, y, 158, H - y);
    wIcon(P.wpn, 12, y + 8); if (!touchOn) tx("Q", 21, y + 2, "#ffd27a", 8, 0);
    rect(27, y + 4, 36, 4, "#3a1010"); rect(27, y + 4, 36 * clamp(R.hp / R.maxHp, 0, 1), 4, "#e84a4a"); rect(27, y + 4, 36 * clamp(R.hp / R.maxHp, 0, 1), 1, "#ff8a7a"); tx(`${Math.ceil(R.hp)}/${R.maxHp}`, 65, y + 1, "#f4ead8", 8, 0);
    if (P.wpn === 1) tx("Nanki", 27, y + 8, "#c9b48c", 8, 0); else for (let i = 0; i < R.ammoMax; i++) rect(27 + i * 4, y + 11, 2, 4, i < P.ammo ? "#e8dcc0" : "#3a2a1a");
    const colP = has("ermitano"), dmax = 0.85 * R.dashMul * (colP ? 0.7 : 1), sy = y + 2;
    slot(101, sy, "⇧", colP ? P.dashCd / dmax : 0, () => { rect(104, sy + 6, 7, 2, "#e8e0d0"); rect(109, sy + 4, 2, 6, "#e8e0d0"); }, colP);
    slot(115, sy, "K", 1 - P.sta / 100, () => { g.fillStyle = "#8a5a2a"; ell(121, sy + 7, 3, 5); rect(120, sy + 5, 2, 1, "#b5201c"); }, true);
    const palOk = amu() && R.dove > 0;
    slot(129, sy, "V", 0, () => bird(136, sy + 8, "paloma", 0, false, 1), palOk);
    const shOn = has("guacamayo"); slot(143, sy, shOn ? String(P.sh3) : "", shOn ? 1 - P.sh3 / 3 : 0, () => { if (shOn) featherIco(149, sy + 8, "guacamayo", -0.5); }, P.sh3 > 0);
  }
  function hud(side: boolean): void {
    btns = [];
    frameBox(2, 2, 32, 12); tx("Menú", 18, 4, "#f4ead8", 8, 1); btns.push({ x: 2, y: 2, w: 32, h: 12, id: 99 });
    frameBox(W - 38, 2, 36, 12); tx(fmt(R.time), W - 20, 4, "#f4ead8", 8, 1);
    if (side) { sideStrip(); rachaHud(2, 18); } else {
    rachaHud(158, H - 14);
    const by = H - 36; frameBox(2, by, 152, 34);
    rect(6, by + 4, 18, 18, "#24180e"); wIcon(P.wpn, 15, by + 12); g.save(); g.globalAlpha = 0.6; wIcon(1 - P.wpn, 12, by + 27); g.restore(); if (!touchOn) tx("Q", 23, by + 22, "#ffd27a", 8, 0);
    rect(28, by + 5, 48, 5, "#3a1010"); rect(28, by + 5, 48 * clamp(R.hp / R.maxHp, 0, 1), 5, "#e84a4a"); rect(28, by + 5, 48 * clamp(R.hp / R.maxHp, 0, 1), 1, "#ff8a7a"); tx(`${Math.ceil(R.hp)}/${R.maxHp}`, 78, by + 2, "#f4ead8", 8, 0);
    const ammoCol = manRel() && relFlash > 0 ? "#ffd21a" : "#e8dcc0";
    for (let i = 0; i < R.ammoMax; i++) rect(28 + i * 4, by + 13, 2, 6, i < P.ammo ? ammoCol : "#3a2a1a");
    if (P.wpn === 1) tx("Nanki", 28 + R.ammoMax * 4 + 2, by + 12, "#c9b48c", 8, 0);
    else if (manRel()) tx(P.ammo + "/" + R.ammoMax, 28 + R.ammoMax * 4 + 2, by + 12, ammoCol, 8, 0);
    if (manRel() && ov === "" && (relHold || ((P.ammo <= 0 && relFlash <= 0 && Math.floor(sT * 3) % 2 === 0) || (relTip > 0 && P.ammo > 0)))) tx(touchOn ? "Recargar" : "C: recargar", 28, by - 10, "#ffd21a", 8, 0);
    rect(28, by + 25, 64, 3, "#0a2028"); rect(28, by + 25, 64 * clamp(R.exp / nextExp(), 0, 1), 3, "#5ae8f0"); tx(`Nv ${R.lvl}`, 94, by + 22, "#5ae8f0", 8, 0);
    const colP = has("ermitano"), dmax = 0.85 * R.dashMul * (colP ? 0.7 : 1);
    slot(118, by + 3, "⇧", colP ? P.dashCd / dmax : 0, () => { rect(121, by + 9, 7, 2, "#e8e0d0"); rect(126, by + 7, 2, 6, "#e8e0d0"); }, colP);
    slot(135, by + 3, "K", 1 - P.sta / 100, () => { g.fillStyle = "#8a5a2a"; ell(141, by + 10, 3, 5); rect(140, by + 8, 2, 1, "#b5201c"); }, true);
    const palOk = amu() && R.dove > 0;
    slot(118, by + 18, "V", 0, () => bird(125, by + 26, "paloma", 0, false, 1), palOk);
    const shOn = has("guacamayo"); slot(135, by + 18, shOn ? String(P.sh3) : "", shOn ? 1 - P.sh3 / 3 : 0, () => { if (shOn) featherIco(141, by + 26, "guacamayo", -0.5); }, P.sh3 > 0);
    }
    if (!side) {
      const mw = Math.min(48, MW), mh = Math.min(28, MH), mx0 = W - 54, my0 = H - 34; frameBox(mx0, my0, 52, 32);
      const sx0 = clamp(Math.floor(P.x / TS) - mw / 2, 0, MW - mw), sy0 = clamp(Math.floor(P.y / TS) - mh / 2, 0, MH - mh);
      g.drawImage(miniC, sx0, sy0, mw, mh, mx0 + 2, my0 + 2, mw, mh);
      const dot = (x: number, y: number, c: string, s: number): void => { const dx = Math.floor(x / TS) - sx0, dy = Math.floor(y / TS) - sy0; if (dx >= 0 && dy >= 0 && dx < mw && dy < mh) rect(mx0 + 2 + dx - (s >> 1), my0 + 2 + dy - (s >> 1), s, s, c); };
      for (const e of ents) dot(e.x, e.y, "#ff3a2a", 1);
      for (const f of feas) if (!f.done) dot(f.x, f.y, "#ffd21a", 2);
      if (exitOpen) dot(exitX, exitY, "#ffffff", 2);
      for (const n of npcs) if (!n.done && (n.k !== "cofre" || chestSeen)) dot(n.x, n.y, "#5ae8d0", 2);
      if (Math.floor(sT * 4) % 2) dot(P.x, P.y, "#ffffff", 2); else dot(P.x, P.y, "#2fd39a", 2);
      if (chtShow > 0) { frameBox(W - 54, H - 48, 52, 13); rect(W - 49, H - 44, 4, 5, "#d8401c"); rect(W - 48, H - 45, 2, 1, "#3a7a30"); tx("x" + R.cht + T(" (Z)", ""), W - 42, H - 46, "#ffb08a", 8, 0); }
      const req = feas.filter((f: Fea) => !f.opt), dn = req.filter((f: Fea) => f.done).length;
      if (STAGES[stageI].k === "lvl") { const lb = NL[STAGES[stageI].id] ? nlLabel(dn, req.length) : [exitOpen ? "¡A la salida!" : `Plumas ${dn}/${req.length}`, exitOpen ? "#ffd27a" : "#f4ead8"]; frameBox(W / 2 - 46, 2, 92, 12); tx(lb[0], W / 2, 4, lb[1], 8, 1); }
      if (STAGES[stageI].id === "tut" && tutStep < TUT.length) { const twMax = touchOn ? 248 : 226, ln = tutPend >= 0 ? ["¡Bien! Siguiente paso..."] : wrapT((touchOn ? TUTT : TUT)[tutStep], twMax, 8), gap = touchOn ? 8 : 9, bh = (touchOn ? 15 : 17) + ln.length * gap, bx = 38, by = 2, bw = W - 78; frameBox(bx, by, bw, bh, "#2a74e8"); ln.forEach((s: string, i: number) => tx(s, W / 2, by + 2 + i * gap, "#fff6c8", 8, 1)); tx("Paso " + (tutStep + 1) + "/" + TUT.length + (touchOn ? "  ·  Botón: Saltar tutorial" : "  ·  Tab: saltar tutorial"), W / 2, by + 2 + ln.length * gap, "#9ad0ff", 8, 1); const pw = Math.max(0, 1 - tutT / TUT_MAX[tutStep]); rect(bx + 8, by + bh - 3, (bw - 16) * pw, 1, "#5ae8d0"); }
      const jag = ents.find((e: Ent) => e.k === "jaguar");
      if (jag) { frameBox(60, 2, 200, 14); rect(64, 9, 192, 4, "#200606"); rect(64, 9, 192 * clamp(jag.hp / jag.max, 0, 1), 4, "#a01818"); tx("EMBOSCADO DE CORTEZA", 160, 1, "#ffd27a", 8, 1); }
    } else {
      frameBox(44, 2, 232, 15); rect(48, 10, 224, 4, "#200606"); { const hf = iw.max * 0.5, fr = iw.ph === 1 ? clamp((iw.hp - hf) / hf, 0, 1) : clamp(iw.hp / hf, 0, 1) * (1 - bar2T / 1.2); if (iw.ph === 2) { rect(47, 9, 226, 6, bar2T > 0 && Math.floor(sT * 12) % 2 ? "#fff" : "#5a1030"); rect(48, 10, 224, 4, "#200606"); } rect(48, 10, 224 * fr, 4, iw.ph === 1 ? "#a01818" : "#c02ad8"); if (iw.ph === 2) rect(48, 10, 224 * fr, 1, "#f0a0ff"); } tx("IWIA", 160, 1, "#ff8a6a", 8, 1);
      frameBox(162, GR + 1, 106, H - GR - 1, "#ffd21a"); rect(166, GR + 11, 98, 4, "#2a1a08"); rect(166, GR + 11, 98 * sun / 100, 4, sunReady && Math.floor(sT * 6) % 2 ? "#fff6c8" : "#ffb21a"); tx(sunReady ? T("SOPLO DEL SOL: ¡X!", "¡SOPLO DEL SOL listo!") : "Soplo del Sol", 215, GR + 2, "#ffd27a", 8, 1);
    }
    if (!side && ov === "" && (bannerT > 0 || (bigT > 0 && bigCard))) {
      let y0 = STAGES[stageI].id === "tut" ? 48 : 18;
      if (bigT > 0 && bigCard) { g.globalAlpha = clamp(bigT * 2, 0, 1); rect(70, y0 - 1, 180, 11, "rgba(10,6,4,0.65)"); rect(70, y0 + 10, 180, 1, "#b5201c"); tx(bigCard, W / 2, y0, "#ffd27a", 9, 1); g.globalAlpha = 1; y0 += 13; }
      if (bannerT > 0) { const ln = wrapT(banner, 290, 8).slice(0, 2); g.globalAlpha = clamp(bannerT * 2, 0, 1); rect(12, y0 - 1, 296, 2 + ln.length * 9, "rgba(10,6,4,0.6)"); ln.forEach((s: string, i: number) => tx(s, W / 2, y0 + i * 9, "#fff0b0", 8, 1)); g.globalAlpha = 1; }
    }
    if (side && bannerT > 0 && ov === "") { g.globalAlpha = clamp(bannerT, 0, 1); const ln = wrapT(banner, 280, 9); ln.forEach((s: string, i: number) => tx(s, W / 2, 22 + i * 11, "#fff0b0", 9, 1)); g.globalAlpha = 1; }
    if (side && bigT > 0 && bigCard) { g.globalAlpha = clamp(bigT, 0, 1); rect(0, 60, W, 34, "rgba(0,0,0,0.6)"); tx(bigCard, W / 2, 64, "#ffd27a", 20, 1); for (let i = 40; i < 280; i += 4) rect(i, 90 + ((i >> 2) % 2), 2, 1, "#b5201c"); g.globalAlpha = 1; }
    if (mUsed > 0 && ov === "") { rect(mx - 3, my, 2, 1, "#fff6c8"); rect(mx + 2, my, 2, 1, "#fff6c8"); rect(mx, my - 3, 1, 2, "#fff6c8"); rect(mx, my + 2, 1, 2, "#fff6c8"); }
    if (muted) tx(T("Silencio (M)", "Silencio"), W - 40, 16, "#a89878", 8, 2);
  }

  // ---------- cajas de diálogo (retrato + nombre + texto) ----------
  // Retrato del Emboscado de corteza: cabeza de camaleón de corteza oscura, lianas y musgo verde, ojo amarillo brillante (igual paleta que drawCorteza)
  function portraitCorteza(x: number, y: number): void {
    const B = "#6a4424", D = "#3e2614", Hh = "#8a6038", K = "#24140a", G1 = "#4a8a30", G2 = "#7ac04a";
    const poly = (pts: number[], c: string): void => { g.fillStyle = c; g.beginPath(); g.moveTo(x + pts[0], y + pts[1]); for (let i = 2; i < pts.length; i += 2) g.lineTo(x + pts[i], y + pts[i + 1]); g.closePath(); g.fill(); };
    g.save(); g.beginPath(); g.rect(x, y, 40, 40); g.clip();
    // cuello y lomo
    poly([22, 40, 25, 29, 40, 25, 40, 40], K); poly([24, 40, 26, 30, 40, 27, 40, 40], B); for (const q of [28, 33, 38]) rect(x + q, y + 29, 1, 9, D);
    // casco (cresta) que sube hacia atrás
    poly([11, 17, 29, 3, 37, 21, 24, 22], K); poly([13, 17, 29, 5, 35, 20, 24, 21], Hh); for (let i = 0; i < 4; i++) rect(x + 17 + i * 4, y + 13 - i * 2, 1, 6 + i, D);
    // cabeza con hocico redondeado hacia la izquierda
    poly([2, 23, 7, 15, 25, 13, 36, 21, 34, 32, 20, 35, 5, 30], K); poly([3, 23, 8, 16, 25, 14, 35, 22, 33, 31, 20, 34, 6, 29], B);
    rect(x + 8, y + 16, 16, 2, Hh);
    // grietas de corteza
    for (const q of [[22, 19, 7], [27, 22, 6], [31, 24, 5], [11, 29, 3], [17, 30, 3]]) rect(x + q[0], y + q[1], 1, q[2], D);
    // boca con dientes
    rect(x + 4, y + 26, 19, 2, K); for (let i = 0; i < 6; i++) rect(x + 6 + i * 3, y + 26, 1, 1, "#f4ead8"); rect(x + 4, y + 22, 1, 1, K);
    // musgo y lianas
    rect(x + 15, y + 10, 8, 2, G1); rect(x + 20, y + 7, 6, 1, G2); rect(x + 26, y + 5, 4, 2, G1); rect(x + 8, y + 15, 6, 2, G1); rect(x + 10, y + 14, 3, 1, G2);
    rect(x + 30, y + 20, 1, 15, G1); rect(x + 29, y + 26, 3, 2, G2); rect(x + 31, y + 33, 2, 2, G1); rect(x + 24, y + 31, 8, 2, G1); rect(x + 26, y + 30, 4, 1, G2);
    rect(x + 6, y + 30, 1, 7, G1); rect(x + 5, y + 35, 3, 2, G2);
    // ojo de torreta con brillo amarillo
    const pu = 0.3 + Math.sin(sT * 3) * 0.12; g.fillStyle = `rgba(255,210,26,${pu})`; g.beginPath(); g.arc(x + 15, y + 21, 8, 0, 6.283); g.fill();
    g.fillStyle = K; g.beginPath(); g.arc(x + 15, y + 21, 6, 0, 6.283); g.fill(); g.fillStyle = D; g.beginPath(); g.arc(x + 15, y + 21, 5, 0, 6.283); g.fill();
    g.fillStyle = "#ffd21a"; g.beginPath(); g.arc(x + 15, y + 21, 3.2, 0, 6.283); g.fill();
    rect(x + 14, y + 19, 2, 4, K); rect(x + 16, y + 19, 1, 1, "#fff6a0");
    g.restore();
  }
  function portrait(k: string, x: number, y: number): void {
    rect(x, y, 40, 40, "#0e0a08");
    if (k === "E") {
      g.drawImage(EFR[5], 2, 0, 19, 19, x + 1, y + 1, 38, 38);
      if (amuWornVis()) {
        g.save(); g.beginPath(); g.rect(x, y, 40, 40); g.clip();
        drawEtsaCollar("front", x + 1 + (10 - 2) * 2, y + 1 + 17 * 2, 2, 0, false);
        g.restore();
      }
    }
    else if ((k === "I" || k === "IE") && iwV16()) portraitIwia16(x, y);
    else if (k === "I" || k === "IE") { const ox = 20 - 7 * 1.25, oy = 20 - (-86) * 1.25; g.save(); g.beginPath(); g.rect(x, y, 40, 40); g.clip(); iwiaDraw(x + ox, y + oy, 1.25, 0, 0, 0.3 + (k === "IE" ? Math.abs(Math.sin(sT * 10)) * 0.4 : 0), false, false, 1); g.restore(); }
    else if (k === "Y" || k === "Q") { const f = [0, 1, 0, 2][Math.floor(sT * 2.5) % 4]; g.drawImage(doveFrm(f), 9, 3, 19, 19, x + 1, y + 1, 38, 38); }
    else if (k === "G") bird(x + 18, y + 26, "garza", 0, false, 3);
    else if (k === "A") { g.fillStyle = `rgba(90,232,208,${0.3 + Math.sin(sT * 2) * 0.1})`; ell(x + 20, y + 20, 15, 18); rect(x + 12, y + 10, 16, 20, "#1a3a38"); rect(x + 14, y + 16, 4, 2, "#5ae8d0"); rect(x + 22, y + 16, 4, 2, "#5ae8d0"); for (let i = 0; i < 4; i++) rect(x + 13 + i * 4, y + 24 + (i % 2), 3, 1, i % 2 ? "#b5201c" : "#ffd21a"); }
    else if (k === "J") portraitCorteza(x, y);
  }
  // Diálogo según el boceto: texto ancho abajo a la izquierda; retrato cuadrado a la derecha (más arriba) con el nombre debajo.
  function dlgBoxCine(ln: Line, n: number, full: boolean): void {
    const who = WHO[ln.w] || WHO.N, hasP = ln.w !== "N", ac = who.tag ? "#ff4a2a" : "#b5201c";
    const PW = 40, boxX = 4, boxW = 312, pad = 4;
    const textR = hasP ? boxX + boxW - pad - PW - 5 : boxX + boxW - 6;
    const lines = wrapT(ln.t, textR - 12, 8);
    const kh = cineId === "c1" || cineId === "c3";
    const textH = 6 + 9 + lines.length * 9 + 11;
    const h = Math.max(textH, hasP ? pad + PW + pad : 0);
    const by = H - 4 - h;
    // una sola caja: texto, nombre y retrato dentro del mismo marco
    rect(boxX, by, boxW, h, "rgba(16,10,8,0.88)");
    rect(boxX, by, boxW, 1, "#0a0605"); rect(boxX, by + h - 1, boxW, 1, "#0a0605"); rect(boxX, by, 1, h, "#0a0605"); rect(boxX + boxW - 1, by, 1, h, "#0a0605");
    rect(boxX + 1, by + 1, boxW - 2, 1, "#8a5a2a"); rect(boxX + 1, by + h - 2, boxW - 2, 1, "#8a5a2a"); rect(boxX + 1, by + 1, 1, h - 2, "#8a5a2a"); rect(boxX + boxW - 2, by + 1, 1, h - 2, "#8a5a2a");
    for (let i = boxX + 4; i < boxX + boxW - 4; i += 4) rect(i, by + 2 + ((i >> 2) % 2), 2, 1, ac);
    if (h > 24) for (let i = boxX + 4; i < boxX + boxW - 4; i += 4) rect(i, by + h - 3 - ((i >> 2) % 2), 2, 1, ac);
    for (const [cx, cy] of [[boxX + 1, by + 1], [boxX + boxW - 2, by + 1], [boxX + 1, by + h - 2], [boxX + boxW - 2, by + h - 2]]) { rect(cx, cy - 1, 1, 3, "#ffd21a"); rect(cx - 1, cy, 3, 1, "#ffd21a"); }
    let px = 0;
    if (hasP) {
      px = boxX + boxW - pad - PW; const py = by + ((h - PW) >> 1);
      rect(px - 3, by + 3, 1, h - 6, "#8a5a2a");
      portrait(ln.w, px, py);
    }
    tx(who.n, 10, by + 5, who.c, 8, 0);
    if (who.tag) tx(who.tag, 12 + tw(who.n, 8), by + 5, "#ff8a6a", 8, 0);
    let rem = n;
    lines.forEach((s: string, i: number) => { tx(s, 10, by + 14 + i * 9, "#f4ead8", 8, 0, rem); rem -= s.length + 1; });
    if (kh && !full) { const s2 = T("Shift »  Retroceso ◂  Tab saltar", "Saltar: omitir"); tx(s2, 10, by + h - 12, "#a89878", 8, 0); }
    // cuando la línea terminó de escribirse, pide Enter (o toque) de forma clara; parpadea para verse
    if (full) { const go = T("Enter ▸", "Toca ▸"); const gx = hasP ? px - 6 : boxX + boxW - 8; if (Math.floor(sT * 2.5) % 2 === 0) tx(go, gx, by + h - 13, "#ffd27a", 9, 2); }
  }
  function dlgBox(ln: Line, n: number, sel: number, full: boolean): void {
    const who = WHO[ln.w] || WHO.N, hasP = ln.w !== "N", ac = who.tag ? "#ff4a2a" : "#b5201c";
    let tr = 316;
    if (hasP) {
      const px = 268, nw = Math.max(48, tw(who.n, 8) + 10), nx = 316 - nw;
      frameBox(px, 96, 48, 48, ac); portrait(ln.w, px + 4, 100);
      frameBox(nx, 145, nw, 15, who.tag ? "#ff4a2a" : "#ffd21a"); tx(who.n, nx + nw / 2, 147, who.c, 8, 1);
      if (who.tag) { const tg = tw(who.tag, 8) + 10; frameBox(316 - tg, 83, tg, 12, "#ff4a2a"); tx(who.tag, 316 - tg / 2, 85, "#ff8a6a", 8, 1); }
      tr = Math.min(px, nx) - 3;
    } else { const nw = tw(who.n, 8) + 10; frameBox(4, 112, nw, 13, "#ffd21a"); tx(who.n, 9, 115, who.c, 8, 0); }
    frameBox(4, 124, tr - 4, 52, ac);
    const lx = 11, lines = wrapT(ln.t, tr - lx - 8, 9); let rem = n;
    lines.forEach((s: string, i: number) => { tx(s, lx, 131 + i * 10, "#f4ead8", 9, 0, rem); rem -= s.length + 1; });
    if (ln.ch && full) { btns = []; ln.ch.forEach((c: string, i: number) => { const yy = 131 + lines.length * 10 + i * 9; tx((i === sel ? "▸ " : "  ") + (i + 1) + ". " + c, lx, yy, i === sel ? "#ffd27a" : "#c9b48c", 8, 0); btns.push({ x: lx, y: yy, w: tr - lx - 6, h: 9, id: i }); }); }
    const kh = scene === "cine" ? cineId === "c1" || cineId === "c3" : R.flags.indexOf("kh") < 0;
    if (kh && !full) { const s = T("Shift »  Retroceso ◂  Tab saltar", scene === "cine" ? "Saltar: omitir" : "Toca para avanzar"), w2 = tw(s, 8) + 6; rect(10, 168, w2, 8, "rgba(16,10,8,0.95)"); tx(s, 13, 168, "#a89878", 8, 0); }
    if (!ln.ch && full && Math.floor(sT * 2.5) % 2 === 0) { const go = T("Enter ▸", "Toca ▸"); tx(go, tr - 4, 166, "#ffd27a", 9, 2); }
  }
  // Lectura: Enter/Espacio/clic completa o avanza · Shift x3 · Retroceso: línea anterior · Tab: saltar
  const rdSpd = (): number => (kd("ShiftLeft", "ShiftRight") ? 3 : 1);
  function updDlg(dt: number): void {
    const d = dlg; if (!d) { ov = ""; return; }
    d.t += dt * rdSpd(); const ln = d.L[d.i], tf = ln.t.length / 45, full = d.t >= tf;
    if (pr("Backspace")) { if (d.i - 1 > d.lk) { d.i--; d.sel = 0; d.t = d.L[d.i].t.length / 45; tone(330, 0.04, "square", 0.015, 0); } return; }
    if (pr("Tab")) { let j = d.i; while (j < d.L.length && !d.L[j].ch) j++; if (j >= d.L.length) close(); else if (j > d.i) { d.i = j; d.t = d.L[j].t.length / 45; d.sel = 0; } return; }
    let go = false;
    if (ln.ch && full) {
      if (pr("ArrowUp", "KeyW")) d.sel = (d.sel + ln.ch.length - 1) % ln.ch.length;
      if (pr("ArrowDown", "KeyS")) d.sel = (d.sel + 1) % ln.ch.length;
      for (let i = 0; i < ln.ch.length; i++) if (pr("Digit" + (i + 1))) { d.sel = i; go = true; }
      if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) { d.sel = b.id; go = true; }
      if (confirmP() || go) { const extra = d.onCh(d.sel); d.L.splice(d.i + 1, 0, ...extra); d.lk = d.i; next(); }
      return;
    }
    if (confirmP() || mClick) { if (!full) d.t = tf; else next(); return; }
    if (d.auto && full && d.t > tf + 1.8) next();
    function next(): void { if (!d) return; d.i++; d.t = 0; d.sel = 0; if (d.i >= d.L.length) close(); }
    function close(): void { if (!d) return; ov = ""; dlg = null; rdG = 0.25; mL = false; if (R.flags.indexOf("kh") < 0) R.flags.push("kh"); d.end(); }
  }

  // ---------- pantallas ----------
  // id de cada opción: 0 Jugar · 1 Elegir sección (solo depuración) · 2 Controles · 3 Leyenda e invención
  const TITLE_IDS = DEBUG ? [0, 1, 2, 3] : [0, 2, 3];
  const TITLE_TXT = ["Jugar", "Elegir sección (para el equipo)", "Controles", "Leyenda e invención"];
  const TITLE_OPTS = TITLE_IDS.map((id: number) => TITLE_TXT[id]);
  function drawTitle(): void {
    scenery(SC(0.9, 0.1, 6, 1, false, 1, false), sT);
    rect(0, 0, W, H, "rgba(0,0,0,0.25)");
    tx("ETSA", W / 2, 16, "#ffd27a", 30, 1); tx("y el demonio Iwia", W / 2, 50, "#f4ead8", 12, 1);
    for (let i = 70; i < 250; i += 4) rect(i, 68 + ((i >> 2) % 2), 2, 1, i % 8 ? "#b5201c" : "#ffd21a");
    btns = []; frameBox(78, 76, 164, DEBUG ? 62 : 49);
    TITLE_OPTS.forEach((o: string, i: number) => { tx((i === menuSel ? "▸ " : "") + o, W / 2, 82 + i * 13, i === menuSel ? "#ffd27a" : "#e8dcc0", 9, 1); btns.push({ x: 80, y: 80 + i * 13, w: 160, h: 13, id: i }); });
    tx("Equipo Pluma viva · ESPOL PyWeekend", W / 2, 142, "#c9b48c", 8, 1);
    tx(T("Flechas/W/S y Enter, o clic · M: sonido", "Toca una opción"), W / 2, 152, "#a89878", 8, 1);
  }
  function drawSelect(): void {
    rect(0, 0, W, H, "#0e0a08"); frameBox(4, 2, 312, 176); tx("Elegir sección", W / 2, 6, "#ffd27a", 9, 1);
    btns = [];
    STAGES.forEach((s: Stage, i: number) => { const y = 20 + i * 11; if (i === menuSel) rect(10, y - 1, 300, 11, "rgba(181,32,28,0.4)"); tx(s.n, 16, y, i === menuSel ? "#ffd27a" : "#e8dcc0", 8, 0); btns.push({ x: 10, y: y - 1, w: 300, h: 11, id: i }); });
    tx(T("Enter: jugar desde ahí (con progreso simulado) · Esc: volver", "Toca una sección para jugarla (con progreso simulado)"), W / 2, 166, "#a89878", 8, 1);
  }
  const INFO: string[][] = [
    ["CONTROLES (teclado y mouse)", "WASD o flechas: moverte", "Mouse: apuntar · Clic izq. o J: atacar", "Q o rueda: cerbatana / Nanki · C: recargar dardos", "Espacio o Shift: dash (desde el nivel 2; lateral: Shift)", "Clic der. o K: Tantar (escudo). A tiempo = parada", "E: hablar · F: abrir · G: cosechar · R (mant.): revivir", "Z: comer chontaduro · V: Yápankam (3 llamadas)", "X: Soplo del Sol (pelea final) · P/Esc: pausa · M: sonido", "Racha: golpes seguidos sin daño suben tu crítico", "Diálogo: Enter/Espacio/clic · Retroceso · Tab: saltar"],
    ["LEYENDA E INVENCIÓN", "De la tradición shuar: Iwia mató a los padres de Etsa", "y lo crio como suyo; se comía a las aves que Etsa cazaba.", "La paloma Yápankam le contó la verdad. Etsa revivió", "a las aves soplando sus plumas y venció a Iwia.", "", "Inventado: pesadilla, regiones, mini jefe, enemigos,", "reflexión, garza, espíritu, Soplo del Sol, amuleto,", "la ayuda de Yápankam y los dones de las aves.", "Las 10 aves son especies reales (guiapuyo.com).", "Tantar, Nanki, dardos, chonta y tzantza: texto del equipo."],
  ];
  function helpRows(sec: HelpSec, info: boolean): HelpRow[] {
    const id = STAGES[stageI].id, out: HelpRow[] = [];
    for (const r of sec.rows) {
      if (!r.only) out.push(r);
      else if (info) out.push({ k: r.k, a: r.a + " (solo en el nivel 1)" });
      else if (r.only === id) out.push(r);
    }
    return out;
  }
  function drawHelpCol(rows: HelpRow[], x: number, y: number, cw: number, lh: number): number {
    let kw = 0, maxA = 0;
    for (const r of rows) { kw = Math.max(kw, tw(r.k, 8)); maxA = Math.max(maxA, tw(r.a, 8)); }
    kw = Math.min(kw, Math.max(0, cw - 5 - maxA));
    for (const r of rows) {
      tx(r.k, x, y, "#ffd27a", 8, 0);
      tx(r.a, x + Math.max(kw, tw(r.k, 8)) + 5, y, "#f4ead8", 8, 0);
      y += lh;
    }
    return y;
  }
  function drawHelp(secs: HelpSec[], info: boolean, x0: number, x1: number, y: number, lh: number): void {
    const mid = (x0 + x1) >> 1, col0 = x0, col1 = mid + 3, w0 = mid - 3 - col0, w1 = x1 - col1;
    tx(secs[0].t, col0, y, "#ffd27a", 8, 0);
    tx(secs[1].t, col1, y, "#ffd27a", 8, 0);
    y += lh;
    const yL = drawHelpCol(helpRows(secs[0], info), col0, y, w0, lh);
    const yR = drawHelpCol(helpRows(secs[1], info), col1, y, w1, lh);
    y = Math.max(yL, yR) + (info ? 5 : 3);
    const drows = helpRows(secs[2], info);
    tx(secs[2].t, col0, y, "#ffd27a", 8, 0);
    y += lh;
    const half = Math.ceil(drows.length / 2);
    drawHelpCol(drows.slice(0, half), col0, y, w0, lh);
    drawHelpCol(drows.slice(half), col1, y, w1, lh);
  }
  function drawInfo(): void {
    rect(0, 0, W, H, "#0e0a08"); frameBox(4, 4, 312, 172);
    if (infoPage === 0) {
      tx(touchOn ? INFOT[0] : INFO[0][0], W / 2, 10, "#ffd27a", 9, 1);
      drawHelp(touchOn ? HELPT : HELP, true, 12, 308, 26, 10);
    } else {
      const p = INFO[infoPage];
      p.forEach((s: string, i: number) => tx(s, i ? 14 : W / 2, 10 + i * 13, i ? "#e8dcc0" : "#ffd27a", i ? 8 : 9, i ? 0 : 1));
    }
    tx(T("Enter o Esc: volver", "Toca para volver"), W / 2, 162, "#a89878", 8, 1);
  }

  // Escenario de cinemáticas 1–4.1: árboles, casas y matas en sitios fijos, sin tapar personajes.
  function cineTree(x: number, h: number, c0: string, c1: string): void {
    const gy = 126;
    rect(x, gy - h, 5, h, "#2a1a10");
    g.fillStyle = c0; ell(x + 2, gy - h, 22, 13);
    g.fillStyle = c1; ell(x - 4, gy - 4 - h, 9, 4);
  }
  function jeaInCine(t: number): void {
    rect(0, 0, W, H, "#4a3018"); for (let x = 0; x < W; x += 7) rect(x, 0, 1, 150, "#3a2410");
    rect(0, 126, W, 54, "#2e2014"); rect(0, 126, W, 2, "#1a120a");
    // puerta a la derecha, con hueco a su izquierda para Iwia (2×) dentro de la casa
    const dg = g.createLinearGradient(0, 60, 0, 126); dg.addColorStop(0, "#e8945a"); dg.addColorStop(1, "#ffd27a"); g.fillStyle = dg; g.fillRect(248, 60, 56, 66);
    g.fillStyle = "rgba(255,210,140,0.12)"; tri(248, 126, 304, 126, 222, 180);
    rect(16, 116, 62, 8, "#a08050"); for (let i = 18; i < 76; i += 4) rect(i, 117, 2, 6, "#806030");
    rect(140, 40, 50, 2, "#5a3a1e"); rect(186, 39, 4, 4, "#c9b48c");
    g.fillStyle = "#5a3418"; ell(44, 70, 10, 16); for (let i = 0; i < 5; i++) rect(38, 60 + i * 5, 12, 1, i % 2 ? "#b5201c" : "#111");
    for (let i = 0; i < 4; i++) { const a = Math.sin(t * 2 + i) * 0.5 + 0.5; g.fillStyle = `rgba(255,230,180,${0.15 + a * 0.15})`; g.fillRect(252 + i * 12, 70 + ((t * 10 + i * 20) % 70), 1, 1); }
  }
  function sceneryCine(o: Scn, t: number, sh: Shot): void {
    const skies = [["#07070f", "#3a0e10"], ["#24304a", "#e8945a"], ["#5aa8c8", "#d8ecc0"], ["#0e0e16", "#3a2838"]];
    const sk = g.createLinearGradient(0, 0, 0, 140); sk.addColorStop(0, skies[o.sky][0]); sk.addColorStop(1, skies[o.sky][1]); g.fillStyle = sk; g.fillRect(0, 0, W, H);
    if (o.sky === 1 || o.sky === 2) { g.fillStyle = o.sky === 1 ? "#ffd27a" : "#fff6c8"; ell(o.sky === 1 ? 268 : 250, o.sky === 1 ? 100 : 28, 13, 13); }
    if (o.sky === 0 && !o.fire) { g.fillStyle = "#d8d8c8"; ell(48, 28, 8, 8); }
    const night = o.dark > 0.2 || o.sky === 0, leaf0 = night ? "#163820" : "#1a4a24", leaf1 = night ? "#1a4a24" : "#2a6a30", bush = night ? "#0c2416" : "#14341e", bush2 = night ? "#102c1a" : "#1a4022";
    // matas bajas a los lados (ya no un muro a la altura del pecho)
    const bushes: number[][] = sh.iw ? [[14, 118, 18]] : (o.huts ? [[14, 118, 18], [310, 120, 16]] : [[16, 118, 20], [48, 121, 16], [292, 119, 20], [318, 121, 16]]);
    for (const b of bushes) { g.fillStyle = (b[0] & 2) ? bush : bush2; ell(b[0], b[1], b[2], b[2] * 0.65); }
    // árboles fijos: troncos en los huecos o al borde, no atravesando tejados ni a Iwia
    if (o.huts) {
      if (sh.iw) cineTree(8, 86, leaf0, leaf1);
      else { cineTree(12, 88, leaf0, leaf1); cineTree(104, 80, leaf0, leaf1); cineTree(214, 76, leaf1, leaf0); }
    } else {
      cineTree(24, 92, leaf0, leaf1); cineTree(58, 76, leaf1, leaf0);
      cineTree(276, 84, leaf0, leaf1); cineTree(308, 68, leaf1, leaf0);
    }
    const GY = 126;
    rect(0, GY, W, H - GY, "#24502a");
    seed = 13; for (let i = 0; i < 60; i++) rect(sra(0, 320), sra(GY, 178), 2, 2, i % 2 ? "#2e6232" : "#1c4222");
    rect(0, GY + 10, W, 6, "#5a4026");
    if (o.huts) {
      // aldea a la izquierda si está Iwia (claro a la derecha); si no, las tres casas a lo ancho
      // base de las casas = GY, la misma línea que los pies de Iwia (126)
      const hx = sh.iw ? [58, 116, 168] : [48, 160, 270];
      for (let i = 0; i < o.huts && i < hx.length; i++) jea(hx[i], GY, o.ruin, o.fire, t);
    }
    if (o.birds && o.huts && !o.fire) for (let i = 0; i < o.huts; i++) { g.fillStyle = "rgba(220,220,220,0.25)"; ell(48 + i * 110 + 6 + Math.sin(t + i) * 3, 100 - ((t * 8 + i * 9) % 24), 3, 2); }
    for (let i = 0; i < o.birds; i++) { const k = SPL[i % 6], x = ((i * 53 + t * (22 + (i % 5) * 6)) % 360) - 20, y = 14 + ((i * 37) % 70) + Math.sin(t * 2 + i) * 4; bird(x, y, k, t * 14 + i, false, 1); }
    if (o.fire) { g.fillStyle = "rgba(255,90,20,0.16)"; g.fillRect(0, 0, W, H); }
    sceneryFx(o, t, false);
  }

  function drawCine(): void {
    const sh = cine[cineI]; if (!sh) return;
    if (sh.card) { rect(0, 0, W, H, "#000"); g.globalAlpha = clamp(Math.min(cineT, (sh.dur || 3) - cineT), 0, 1); tx(sh.card, W / 2, 78, "#f4ead8", 14, 1); for (let i = 100; i < 220; i += 4) rect(i, 100 + ((i >> 2) % 2), 2, 1, "#b5201c"); g.globalAlpha = 1; return; }
    const t = cineT + cineI * 7;
    const silIw = !!(sh.iw && sh.iw[2] === 2);
    if (sh.bg === "jea") { if (iwia16On()) jeaInCine(t); else jeaIn(t); } else if (sh.s) { if (iwia16On()) sceneryCine(sh.s as Scn, t, sh); else scenery(sh.s as Scn, t, silIw ? "back" : "all"); }
    if (sh.bg === "lair") { g.fillStyle = "#16121a"; tri(0, 160, 40, 120, 90, 160); tri(170, 160, 200, 132, 230, 160); for (let i = 0; i < 6; i++) rect(20 + i * 30, 156, 6, 2, "#c8bca8"); if (Math.sin(t * 1.3) > 0.985) { g.fillStyle = "rgba(255,255,255,0.35)"; g.fillRect(0, 0, W, H); } }
    if (sh.beam) { const bx = (iwia16On() && sh.dove) ? sh.dove[0] : 214; g.fillStyle = `rgba(255,250,230,${0.12 + Math.sin(t * 2) * 0.03})`; tri(bx - 24, 0, bx + 26, 0, bx + 14, 150); tri(bx - 24, 0, bx - 14, 150, bx + 14, 150); }
    if (sh.iw) { const sil = sh.iw[2] === 2, talk = cine[cineI].L[lineI] && (cine[cineI].L[lineI].w === "I" || cine[cineI].L[lineI].w === "IE"); if (iwV16()) drawIwia16(sh.iw[0], sh.iw[1], t); else iwiaDraw(sh.iw[0], sh.iw[1], 1, Math.sin(t) * 0.1, Math.sin(t * 0.8) * 0.1, talk ? 0.3 + Math.abs(Math.sin(t * 10)) * 0.5 : 0.1, sil, false, 1); }
    if (silIw && sh.s && !iwia16On()) { scenery(sh.s as Scn, t, "front"); sceneryFx(sh.s as Scn, t, false); }
    if (sh.dove) doveBig(sh.dove[0], sh.dove[1], t, true, true);
    if (sh.etsa) {
      let x = sh.etsa[0], f = sh.etsa[2]; if (sh.walk) { x += cineT * 7; f = 1 + (Math.floor(cineT * 7) % 4); }
      // Etsa 2× en toda la sección 1 (c1), incluida la casa solo (toma 1), la selva y la paloma.
      // En la sección 3 (después del tutorial) y en el juego sigue a 32 px.
      if (iwia16On() && STAGES[stageI].id === "c1") {
        const im = EFR[f] || EFR[0], sc = 2, ey = sh.etsa[1];
        g.save(); g.imageSmoothingEnabled = false; g.translate(R0(x), R0(ey));
        g.drawImage(im, 0, 0, im.width, im.height, -11 * sc, -(im.height * sc - 1), im.width * sc, im.height * sc);
        g.restore();
      } else drawEtsa(x, sh.etsa[1], f, false, false);
    }
    if (sh.lab) { frameBox(6, 6, tw(sh.lab, 9) + 12, 15); tx(sh.lab, 12, 9, "#ffd27a", 9, 0); }
    const ln = sh.L[lineI]; if (ln) dlgBoxCine(ln, Math.floor(lineT * 45), lineT * 45 >= ln.t.length);
    if (isAmuLine() && amuFly >= 0 && amuFly < 2) {
      for (const p of amuTrail) {
        if (p.a <= 0) continue;
        g.globalAlpha = Math.max(0, p.a) * 0.7;
        g.fillStyle = "#ffe28a"; g.fillRect(R0(p.x), R0(p.y), 1, 1);
        g.fillStyle = "#fff6c8"; g.fillRect(R0(p.x) - 1, R0(p.y), 1, 1);
      }
      g.globalAlpha = 1;
      const q = amuFly < 0.4 ? doveNeckPt() : amuArcPt((amuFly - 0.4) / 1.6);
      const glow = amuFly < 0.4 ? 0.85 + Math.sin((cineT + sT) * 12) * 0.15 : 0.7;
      drawAmulet(q[0], q[1], glow);
    }
    if (amuFlash > 0 && amuWornVis() && sh.etsa) {
      const c = etsaChestPt();
      const ga = g.globalAlpha;
      g.globalAlpha = ga * Math.min(1, amuFlash * 2.5);
      g.fillStyle = "#fff6c8";
      for (const p of [[-5, 0], [5, 0], [0, -5], [0, 5], [-3, -3], [3, -3], [-3, 3], [3, 3], [-6, 1], [6, -1], [0, 0]]) g.fillRect(R0(c[0]) + p[0], R0(c[1]) + p[1], 1, 1);
      g.globalAlpha = ga;
    }
    if (!touchOn) tx("Tab: saltar", W - 4, 3, "#c9b48c", 8, 2);
    if (cineT < 0.4) { g.fillStyle = `rgba(0,0,0,${1 - cineT / 0.4})`; g.fillRect(0, 0, W, H); }
  }
  function updCine(dt: number): void {
    R.time += dt; cineT += dt;
    if (pr("Tab")) { endCine(); return; }
    const sh = cine[cineI]; if (!sh) { endCine(); return; }
    const nextShot = (): void => { cineI++; cineT = 0; lineI = 0; lineT = 0; if (cineI >= cine.length) endCine(); };
    if (sh.card) { if (cineT > (sh.dur || 3) || ((confirmP() || mClick) && cineT > 0.6)) nextShot(); return; }
    const ln = sh.L[lineI]; if (!ln) { nextShot(); return; }
    const t0 = lineT; lineT += dt * rdSpd();
    if (t0 <= 0 && ln.w === "Y") chirp("paloma");
    if (pr("Backspace")) {
      if (lineI > 0) lineI--; else if (cineI > 0 && !cine[cineI - 1].card && cine[cineI - 1].L.length) { cineI--; lineI = cine[cineI].L.length - 1; cineT = 1; }
      const pl = cine[cineI].L[lineI]; lineT = pl ? pl.t.length / 45 : 0; syncAmuCine(); tone(330, 0.04, "square", 0.015, 0); return;
    }
    const tf = ln.t.length / 45, full = lineT >= tf;
    const adv = (): void => { lineI++; lineT = 0; if (lineI >= sh.L.length) nextShot(); };
    if (isAmuLine()) {
      if (amuFly < 0) amuFly = amuDone ? 2 : 0;
      if (amuFly < 2) {
        amuFly = Math.min(2, amuFly + dt);
        const fly = amuFly > 0.4 ? (amuFly - 0.4) / 1.6 : 0;
        if (amuFly >= 0.4) {
          const q = amuArcPt(fly);
          amuTrail.push({ x: q[0], y: q[1], a: 1 });
          if (amuTrail.length > 18) amuTrail.shift();
        }
        if (amuFly >= 2) amuFinish(true);
      }
    } else if (amuFly >= 0 && amuFly < 2) { amuFly = -1; amuTrail.length = 0; }
    if (amuFlash > 0) amuFlash = Math.max(0, amuFlash - dt);
    for (const p of amuTrail) p.a -= dt * 1.8;
    while (amuTrail.length && amuTrail[0].a <= 0) amuTrail.shift();
    // el jugador controla el ritmo: primera pulsación completa el texto; la segunda avanza. Sin auto-avance.
    if (confirmP() || mClick) {
      if (isAmuLine() && amuFly >= 0 && amuFly < 2) { amuFinish(true); lineT = tf; adv(); return; }
      if (!full) lineT = tf; else adv();
      return;
    }
  }
  function drawCamp(): void {
    scenery(SC(0.8, 0.25, 0, 1, false, 0, false), sT);
    const fx = 60, fy = 150; for (let i = 0; i < 5; i++) { const h = 8 + Math.sin(sT * 9 + i) * 3; g.fillStyle = i % 2 ? "#ffd21a" : "#ff6a1a"; tri(fx - 6 + i * 3, fy, fx - 3 + i * 3, fy, fx - 4 + i * 3, fy - h); } rect(fx - 9, fy, 18, 2, "#4a2e18");
    g.fillStyle = "rgba(255,160,60,0.12)"; ell(fx, fy - 6, 50, 30);
    drawEtsa(36, 160, 0, false, false); R.birds.forEach((sp: Sp, i: number) => bird(14 + (i % 5) * 18, 100 + Math.floor(i / 5) * 16 + Math.sin(sT * 2 + i) * 2, sp, sT * 10 + i, i % 2 === 0, 1)); if (amu()) bird(84, 74 + Math.sin(sT * 2) * 2, "paloma", sT * 8, true, 1);
    frameBox(104, 8, 212, 168); tx("Campamento", 210, 12, "#ffd27a", 10, 1);
    tx(`Nv ${R.lvl} · Vida ${Math.ceil(R.hp)}/${R.maxHp} · Aves ${birdCount()}/10 · Tiempo ${fmt(R.time)}`, 210, 26, "#e8dcc0", 8, 1);
    rect(110, 38, 4, 5, "#d8401c"); tx(`Chontaduros: ${R.cht}`, 117, 36, "#ffb08a", 8, 0); if (campNext === 4) tx("Gasta chontaduros en mejoras", 310, 36, "#7cff7a", 8, 2);
    btns = []; let y0 = 62;
    if (campNew.length) { tx("Las aves que salvaste te agradecen:", 110, 48, "#c9b48c", 8, 0); campNew.forEach((sp: Sp, i: number) => { const y = 60 + i * 20; bird(117, y + 6, sp, sT * 12 + i, false, 1); tx(AB[sp].n, 127, y, "#ffd27a", 8, 0); tx(touchOn && sp === "ermitano" ? "Dash desbloqueado: botón Dash" : AB[sp].d, 127, y + 9, "#a8e8b0", 8, 0); }); y0 = 64 + campNew.length * 20; }
    else tx("Tus aves y sus dones siguen contigo.", 110, 48, "#c9b48c", 8, 0);
    const rows: string[] = [];
    for (const o of offers) rows.push(`${bought.indexOf(o.id) >= 0 ? "✓ " : ""}${perkName(o.id)} — ${o.c} chontaduros`);
    rows.push("Continuar ▸ " + (STAGES[campNext] ? STAGES[campNext].n : ""));
    rows.forEach((s: string, i: number) => { const y = y0 + i * 14; if (i === campSel) rect(108, y - 2, 204, 13, "rgba(181,32,28,0.45)"); tx(s, 114, y, i === campSel ? "#ffd27a" : "#e8dcc0", 8, 0); btns.push({ x: 108, y: y - 2, w: 204, h: 14, id: i }); });
    const r2 = campSel < offers.length ? (PERKS.find((p: { id: string }) => p.id === offers[campSel].id) || PERKS[0]).d : "Se guarda tu progreso al empezar la siguiente etapa";
    wrapT(r2, 196, 8).forEach((s: string, i: number) => tx(s, 112, 144 + i * 9, "#a8c8b0", 8, 0));
    tx(T("Enter confirmar · 1/2 comprar · ↑/↓ elegir", "Toca una opción"), 210, 164, "#a89878", 8, 1);
  }
  function updCamp(dt: number): void {
    // subida de nivel pendiente: se elige al entrar al campamento
    if (ov === "lvlup") { updOverlay(dt); return; }
    if (pendLv > 0) { openLvlUp(); return; }
    R.time += dt; campLock -= dt; const n = 1 + offers.length;
    if (pr("ArrowUp", "KeyW")) { campSel = (campSel + n - 1) % n; campAuto = 0; } if (pr("ArrowDown", "KeyS")) { campSel = (campSel + 1) % n; campAuto = 0; }
    let act = confirmP();
    for (let q = 0; q < offers.length && q < 2; q++) if (pr(q === 0 ? "Digit1" : "Digit2", q === 0 ? "Numpad1" : "Numpad2")) { campSel = q; act = true; campAuto = 0; }
    if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) { campSel = b.id; act = true; campAuto = 0; }
    if (campGo > 0) { campGo -= dt; if (campGo <= 0) { goStage(campNext); return; } }
    if (campAuto > 0 && campLock <= 0) { campAuto -= dt; if (campAuto <= 0) { goStage(campNext); return; } }
    if (!act || campLock > 0) return;
    if (campSel < offers.length) { const o = offers[campSel]; if (bought.indexOf(o.id) >= 0) return; if (R.cht >= o.c) { R.cht -= o.c; bought.push(o.id); applyPerk(o.id); tone(660, 0.1, "sine", 0.04, 300); const nx = offers.findIndex((q: { id: string; c: number }) => bought.indexOf(q.id) < 0 && R.cht >= q.c); campSel = nx >= 0 ? nx : offers.length; campAuto = 0; if (nx < 0) campGo = 0.7; } else tone(140, 0.15, "square", 0.03, 0); }
    else goStage(campNext);
  }
  function drawCredits(): void {
    scenery(SC(1, 0.35, 12, 2, false, 2, false), sT); rect(0, 0, W, H, "rgba(0,0,0,0.45)");
    const y0 = H - sT * 30;
    CREDITS.forEach((s: string, i: number) => { const y = y0 + i * 12; if (y > -12 && y < H) tx(s, W / 2, y, i === 0 || s === s.toUpperCase() ? "#ffd27a" : "#f4ead8", i === 0 ? 12 : 8, 1); });
    const endY = y0 + CREDITS.length * 12 + 10; if (endY < H) tx(`Tu tiempo: ${fmt(R.time)} · Aves rescatadas: ${birdCount()}/10 · Nivel ${R.lvl}`, W / 2, Math.max(70, endY), "#a8e8b0", 8, 1);
    rect(W - 104, 0, 104, 13, "rgba(0,0,0,0.7)"); tx(T("Enter: volver al título", "Toca: volver al título"), W - 4, 3, "#a89878", 8, 2);
  }
  function drawOverlays(): void {
    if (ov === "dialog" && dlg) { const ln = dlg.L[dlg.i]; dlgBox(ln, Math.floor(dlg.t * 45), dlg.sel, dlg.t * 45 >= ln.t.length); }
    else if (ov === "codex") {
      const c = CODEX[codexK]; rect(0, 0, W, H, "rgba(0,0,0,0.55)"); frameBox(20, 14, 280, 152, "#ffd21a");
      tx("Códice: " + c.t, W / 2, 20, "#ffd27a", 10, 1); let y = 38;
      for (const s of wrapT(c.d, 260, 9)) { tx(s, 30, y, "#f4ead8", 9, 0); y += 11; } y += 5;
      for (const s of wrapT(touchOn && CODEXT[codexK] ? CODEXT[codexK] : c.g, 260, 8)) { tx(s, 30, y, "#a8e8d0", 8, 0); y += 10; }
      tx(["corteza", "cueva", "cascada", "aves"].indexOf(codexK) >= 0 ? "Creado para el juego." : "Basado en relatos de la tradición shuar.", W / 2, 142, "#a89878", 8, 1); tx(T("Enter para continuar", "Toca para continuar"), W / 2, 153, "#ffd27a", 8, 1);
    } else if (ov === "lvlup") {
      rect(0, 0, W, H, "rgba(0,0,0,0.6)"); tx(`¡Nivel ${R.lvl}! Elige una mejora ${T("(1, 2, 3 o clic)", "(toca una)")}`, W / 2, 34, "#ffd27a", 10, 1); btns = [];
      lvOpts.forEach((id: string, i: number) => { const p = PERKS.find((q: { id: string }) => q.id === id) || PERKS[0], x = 14 + i * 100; frameBox(x, 54, 92, 70, "#5ae8f0"); tx(`[${i + 1}]`, x + 46, 58, "#ffd27a", 8, 1); wrapT(p.n, 82, 9).forEach((s: string, j: number) => tx(s, x + 46, 72 + j * 11, "#f4ead8", 9, 1)); wrapT(p.d, 82, 8).forEach((s: string, j: number) => tx(s, x + 46, 96 + j * 9, "#a8c8b0", 8, 1)); btns.push({ x, y: 54, w: 92, h: 70, id: i }); });
    } else if (ov === "pause") {
      rect(0, 0, W, H, "rgba(0,0,0,0.65)"); frameBox(14, 8, 292, 164); tx("PAUSA", W / 2, 12, "#ffd27a", 11, 1);
      drawHelp(touchOn ? HELPT : HELP, false, 18, 302, 23, 8);
      btns = []; ["Seguir", "Reiniciar", "Pantalla", muted ? "Sonido: no" : "Sonido: sí", "Título"].forEach((s: string, i: number) => { const x = 22 + i * 57; frameBox(x, 128, 54, 14); tx(s, x + 27, 130, i === menuSel ? "#ffd27a" : "#e8dcc0", 8, 1); btns.push({ x, y: 128, w: 54, h: 14, id: i }); });
      { const bx = W / 2 - 34; frameBox(bx, 145, 68, 14, "#5ae8d0"); tx(`Mis aves ${birdCount()}/10`, W / 2, 147, menuSel === 5 ? "#ffd27a" : "#e8dcc0", 8, 1); btns.push({ x: bx, y: 145, w: 68, h: 14, id: 5 }); }
      tx(`Etapa: ${STAGES[stageI].n}${T(" · flechas y Enter", "")}`, W / 2, 162, "#a89878", 8, 1);
    } else if (ov === "aves") {
      rect(0, 0, W, H, "rgba(0,0,0,0.7)"); frameBox(8, 4, 304, 172, "#5ae8d0");
      tx("MIS AVES", 18, 9, "#ffd27a", 10, 0); tx(`Aves ${birdCount()}/10`, W / 2 + 10, 10, "#a8e8b0", 9, 1); tx(`Pág. ${avPg + 1}/2`, 302, 10, "#a89878", 8, 2);
      const list: BK[] = (["paloma"] as BK[]).concat(SPL);
      list.slice(avPg * 5, avPg * 5 + 5).forEach((k: BK, i: number) => {
        const y = 25 + i * 24, got = k === "paloma" ? amu() : R.birds.indexOf(k as Sp) >= 0;
        rect(14, y - 2, 292, 23, i % 2 ? "rgba(255,255,255,0.04)" : "rgba(255,255,255,0.08)");
        if (got) { if (k === "paloma") g.drawImage(doveFrm([0, 1, 0, 2][Math.floor(sT * 2.5) % 4]), 9, 1, 20, 20, 20, y, 20, 20); else bird(30, y + 10, k, sT * 6 + i, false, 1); } else { birdSil(30, y + 10, k); tx("?", 30, y + 3, "#c9b48c", 8, 1); }
        if (!got) { tx("???", 46, y, "#8a7a68", 9, 0); tx(k === "paloma" ? "Sigue la historia para conocerla" : "Sopla su pluma para rescatarla", 46, y + 11, "#6a6058", 8, 0); return; }
        if (k === "paloma") { tx("Yápankam, la paloma", 46, y, "#f4f4f4", 9, 0); tx(`Llamadas a Yápankam: ${R.dove} de 3`, 46, y + 11, "#a8e8f0", 8, 0); return; }
        const a = AB[k as Sp], d = touchOn && k === "ermitano" ? "Dash desbloqueado: botón Dash" : a.d;
        tx(a.n, 46, y, "#ffd27a", 9, 0); tx(d.indexOf(a.a) === 0 ? d : a.a + ": " + d, 46, y + 11, "#a8e8b0", 8, 0);
      });
      btns = [{ x: 14, y: 155, w: 40, h: 15, id: 1 }, { x: W / 2 - 34, y: 155, w: 68, h: 15, id: 0 }, { x: 266, y: 155, w: 40, h: 15, id: 2 }];
      frameBox(14, 155, 40, 15, avPg === 0 ? "#4a4038" : "#5ae8d0"); tx("◂ Ant.", 34, 158, avPg === 0 ? "#6a6058" : "#e8dcc0", 8, 1);
      frameBox(W / 2 - 34, 155, 68, 15, "#ffd27a"); tx("Volver", W / 2, 158, "#ffd27a", 8, 1);
      frameBox(266, 155, 40, 15, avPg === 1 ? "#4a4038" : "#5ae8d0"); tx("Sig. ▸", 286, 158, avPg === 1 ? "#6a6058" : "#e8dcc0", 8, 1);
      if (!touchOn) tx("←/→ página · Enter o Esc: volver", W / 2, 146, "#a89878", 8, 1);
    } else if (ov === "dead") {
      rect(0, 0, W, H, "rgba(20,0,0,0.65)"); tx("ETSA CAYÓ", W / 2, 60, "#ff6a4a", 16, 1); tx(T("Enter: reintentar desde el inicio de esta etapa", "Toca para reintentar desde el inicio de esta etapa"), W / 2, 92, "#f4ead8", 9, 1); if (!touchOn) tx("Esc: volver al título", W / 2, 106, "#a89878", 8, 1);
    }
  }
  function updOverlay(dt: number): void {
    if (ov === "dialog") updDlg(dt);
    else if (ov === "codex") { if (confirmP() || mClick) ov = ""; }
    else if (ov === "lvlup") {
      let c = -1; for (let i = 0; i < 3; i++) if (pr("Digit" + (i + 1))) c = i;
      if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) c = b.id;
      if (c >= 0 && c < lvOpts.length) { applyPerk(lvOpts[c]); pendLv--; ov = ""; tone(784, 0.2, "triangle", 0.05, 0); say(perkName(lvOpts[c]) + " ✓", 1.6); }
    } else if (ov === "pause") {
      if (pr("ArrowLeft", "KeyA")) menuSel = (menuSel + 5) % 6; if (pr("ArrowRight", "KeyD")) menuSel = (menuSel + 1) % 6; if (pr("ArrowDown", "KeyS")) menuSel = 5; if (pr("ArrowUp", "KeyW") && menuSel === 5) menuSel = 0;
      let c = -1; if (pr("Enter")) c = menuSel; if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) c = b.id;
      if (pr("Escape", "KeyP")) c = 0;
      if (c === 0) ov = ""; else if (c === 1) restartStage(); else if (c === 2) { const el = box as HTMLElement & { webkitRequestFullscreen?: () => void; webkitRequestFullScreen?: () => void }, doc = document as Document & { webkitFullscreenElement?: Element; webkitExitFullscreen?: () => void };
        try {
          if (document.fullscreenElement || doc.webkitFullscreenElement) {
            if (document.exitFullscreen) void document.exitFullscreen();
            else if (doc.webkitExitFullscreen) doc.webkitExitFullscreen();
          } else {
            const req = el.requestFullscreen || el.webkitRequestFullscreen || el.webkitRequestFullScreen;
            if (req) { const pr2 = req.call(el) as Promise<void> | void; if (pr2 && typeof (pr2 as Promise<void>).catch === "function") (pr2 as Promise<void>).catch(() => say("Pantalla completa no disponible aquí", 2)); }
            else say("En este celular no hay pantalla completa. El juego ya se ajusta al área visible; úsalo en horizontal.", 3);
          }
        } catch (err) { say("Pantalla completa no disponible aquí", 2); } } else if (c === 3) { muted = !muted; if (master) master.gain.value = muted ? 0 : 0.7; } else if (c === 4) { ov = ""; scene = "title"; menuSel = 0; } else if (c === 5) { ov = "aves"; avPg = 0; }
    } else if (ov === "aves") {
      let c = -1; if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) c = b.id;
      if (pr("ArrowLeft", "KeyA") || c === 1) avPg = 0; if (pr("ArrowRight", "KeyD") || c === 2) avPg = 1;
      if (pr("Enter", "Escape", "KeyP", "Backspace") || c === 0) { ov = "pause"; menuSel = 5; }
    } else if (ov === "dead") { if ((pr("Enter") || mClick) && sT > 0.5) restartStage(); else if (pr("Escape")) { ov = ""; scene = "title"; menuSel = 0; } }
  }

  // ---------- música muy simple ----------
  let musT = 0, musStep = 0;
  function music(dt: number): void {
    ambience(dt);
    musT += dt; const st = scene === "side" ? (iw.ph === 2 ? (iw.rage ? 0.15 : 0.17) : 0.21) : 0.3; if (musT < st) return; musT -= st; const s = musStep++ % 16;
    if (scene === "top") { if (s % 4 === 0) tone(PEN[0] / (reg ? 2 : 1), 0.5, "triangle", 0.012, 0); if (s === 6 || s === 14) tone(PEN[(R.revived + s) % 8], 0.25, "sine", 0.01, 0); if (R.revived > 0 && Math.random() < 0.02 + R.revived * 0.002) chirp(pick(R.birds.length ? R.birds : SPL)); }
    else if (scene === "side") {
      // música de jefe original: bombo, golpe, bajo en ostinato con tritono; con la 2ª barra, más rápida y con capas
      const p2 = iw.ph === 2, b = BOSSB[(s >> 1) % 8];
      if (s % 4 === 0) tone(120, 0.12, "sine", 0.05, -80);
      if (s % 8 === 4) noise(0.08, 1800, 0.8, 0.03);
      if (s % 2 === 0) tone(b, 0.18, "sawtooth", 0.018, 0);
      if (p2) { if (s % 2 === 1) noise(0.03, 6000, 1, 0.012); if (s % 4 === 2) tone(b * 4, 0.1, "square", 0.008, 0); if (iw.rage && s % 4 === 3) tone(120, 0.1, "sine", 0.04, -80); }
    }
    else if (scene === "cine" && STAGES[stageI].id === "c3" && cine[cineI] && cine[cineI].dove) {
      // motivo emotivo de la paloma (la verdad): melodía suave en la menor con pedal grave
      if (s % 2 === 0) { const f = MOT[motI++ % MOT.length]; if (f) { tone(f, 0.9, "sine", 0.014, 0); tone(f / 2, 1.2, "triangle", 0.005, 0); } }
      if (s % 8 === 0) tone(110, 2.4, "sine", 0.01, 0);
    }
    else if (scene === "cine" || scene === "camp") { if (s % 8 === 0) tone(PEN[s % 3] / 2, 1.6, "sine", 0.012, 0); }
    else if (scene === "title" || scene === "credits") { if (s % 2 === 0) tone(PEN[(s * 3) % 8], 0.4, "triangle", 0.01, 0); }
  }

  // ---------- bucle principal ----------
  function update(dt: number): void {
    sT += dt;
    bannerT -= dt; if (bannerT <= 0 && sayQs.length && (scene === "top" || scene === "side")) { const q = sayQs.shift() as [string, number]; say(q[0], q[1]); } bigT -= dt; hlT -= dt; chtShow -= dt; hurtFl -= dt; relFlash -= dt; relTip -= dt; shake = Math.max(0, shake - dt * 25);
    for (const p of parts) { p.x += p.vx * dt; p.y += p.vy * dt; p.vx *= 0.92; p.vy = p.vy * 0.92 + p.gr * dt; p.life -= dt; }
    parts = parts.filter((p: Part) => p.life > 0);
    for (const f of flos) { f.t -= dt; f.y -= 18 * dt; } flos = flos.filter((f: Flo) => f.t > 0);
    if (pr("KeyM")) { muted = !muted; if (master) master.gain.value = muted ? 0 : 0.7; }
    if (scene === "title") {
      const nT = TITLE_OPTS.length; menuSel = Math.min(menuSel, nT - 1);
      if (pr("ArrowUp", "KeyW")) menuSel = (menuSel + nT - 1) % nT; if (pr("ArrowDown", "KeyS")) menuSel = (menuSel + 1) % nT;
      let ci = -1; if (pr("Enter", "Space")) ci = menuSel; if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) ci = b.id;
      const c = ci >= 0 && ci < nT ? TITLE_IDS[ci] : -1;
      if (c === 0) { R = newRun(); goStage(0); } else if (c === 1 && DEBUG) { scene = "select"; menuSel = 0; } else if (c === 2 || c === 3) { scene = "info"; infoPage = c === 2 ? 0 : 1; }
      return;
    }
    if (scene === "select" && !DEBUG) { scene = "title"; menuSel = 0; return; }
    if (scene === "select") {
      const n = STAGES.length; if (pr("ArrowUp", "KeyW")) menuSel = (menuSel + n - 1) % n; if (pr("ArrowDown", "KeyS")) menuSel = (menuSel + 1) % n;
      let c = -1; if (pr("Enter", "Space")) c = menuSel; if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) c = b.id;
      if (pr("Escape")) { scene = "title"; menuSel = 1; return; }
      if (c >= 0) { R = preset(c); goStage(c); }
      return;
    }
    if (scene === "info") { if (pr("Enter", "Escape", "Space") || mClick) { scene = "title"; menuSel = Math.max(0, TITLE_IDS.indexOf(infoPage ? 3 : 2)); } return; }
    if (scene === "credits") { if (pr("Enter", "Escape") || (mClick && sT > 2)) { scene = "title"; menuSel = 0; } return; }
    if (scene === "cine") { updCine(dt); return; }
    if (scene === "camp") { updCamp(dt); return; }
    // escenas jugables (top / side)
    if (manRel() && P.ammo <= 0 && !relTaught) relHold = true;
    if (manRel() && relHold && pr("KeyC")) startRel();
    if (relHold && touchOn) { hlB = "rel"; hlT = Math.max(hlT, 0.3); }
    if (ov !== "") { updOverlay(dt); return; }
    if (pr("Escape", "KeyP")) { ov = "pause"; menuSel = 0; return; }
    if (mClick) for (const b of btns) if (b.id === 99 && mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) { ov = "pause"; menuSel = 0; mClick = false; mL = false; return; }
    if (codexQ.length) { codexK = codexQ.shift() as string; ov = "codex"; return; }
    if (pendLv > 0) { openLvlUp(); return; }
    // tras cerrar un diálogo, Enter/Espacio/clic no se filtran al juego (ni ataque, ni dash, ni salto)
    // 2 s sin mover el mouse: vuelve la puntería automática (igual que solo con teclado)
    if (mUsed > 0) mUsed -= dt;
    if (rdG > 0) { rdG -= dt; for (const k of ["Space", "ShiftLeft", "ShiftRight", "Enter", "KeyE", "KeyF", "KeyG", "KeyW", "ArrowUp"]) hit[k] = false; mL = false; mClick = false; P.cd = Math.max(P.cd, rdG); }
    if (scene === "top") updTop(dt); else updSide(dt);
  }
  function render(): void {
    g.setTransform(1, 0, 0, 1, 0, 0); g.globalAlpha = 1; g.globalCompositeOperation = "source-over"; g.imageSmoothingEnabled = false;
    if (scene === "title") drawTitle(); else if (scene === "select") drawSelect(); else if (scene === "info") drawInfo(); else if (scene === "cine") drawCine(); else if (scene === "camp") { drawCamp(); if (ov === "lvlup") drawOverlays(); } else if (scene === "credits") drawCredits();
    else { if (scene === "top") drawTop(); else drawSide(); hud(scene === "side"); drawOverlays(); if (manRel() && relHold && ov !== "" && scene === "top") tx(touchOn ? "Recargar" : "C: recargar", 50, 4, "#ffd21a", 8, 0); }
    dc.setTransform(1, 0, 0, 1, 0, 0); dc.fillStyle = "#000"; dc.fillRect(0, 0, cv.width, cv.height); dc.imageSmoothingEnabled = false;
    dc.drawImage(scr, ox, oy, W * K, H * K);
    if (touchOn) drawTouch();
  }

  // ---------- controles táctiles: joystick flotante a la izquierda, botones a la derecha ----------
  interface TBtn { id: string; k: string; l: string; x: number; y: number; r: number }
  const vertical = (): boolean => touchOn && cssH > cssW;
  const playT = (): boolean => (scene === "top" || scene === "side") && ov === "";
  function safeInsets(): { l: number; r: number; t: number; b: number } {
    let t = 0, r = 0, b = 0, l = 0;
    try {
      const d = document.createElement("div");
      d.style.cssText = "position:fixed;left:0;top:0;width:0;height:0;pointer-events:none;visibility:hidden;padding:env(safe-area-inset-top,0px) env(safe-area-inset-right,0px) env(safe-area-inset-bottom,0px) env(safe-area-inset-left,0px)";
      document.documentElement.appendChild(d);
      const cs = window.getComputedStyle(d);
      t = parseFloat(cs.paddingTop) || 0; r = parseFloat(cs.paddingRight) || 0; b = parseFloat(cs.paddingBottom) || 0; l = parseFloat(cs.paddingLeft) || 0;
      if (d.parentNode) d.parentNode.removeChild(d);
    } catch (err) { /* */ }
    return { t, r, b, l };
  }
  const TMIN = 44;
  function touchNeed(): { l: number; r: number } {
    return { l: Math.max(88, Math.min(120, cssW * 0.14)), r: Math.max(100, Math.min(128, cssW * 0.14)) };
  }
  function useTouchGutters(): boolean { return (isTight(visBox()) || touchOn) && cssW >= cssH; }
  interface TouchUI { jx: number; jy: number; jr: number; x0: number; y0: number; x1: number; y1: number; L: TBtn[] }
  function touchUI(): TouchUI {
    const ins = safeInsets(), m = 6, rs = rightSafe();
    const x0 = ins.l + m, y0 = ins.t + m, x1 = cssW - ins.r - rs - m, y1 = cssH - ins.b - m;
    const gx = ox / dpr, gw = (W * K) / dpr, gapG = 6;
    let left1 = gx > 8 ? gx - gapG : x0 + Math.max(TMIN + 8, (x1 - x0) * 0.22);
    let right0 = gx + gw + gapG;
    if (left1 - x0 < TMIN + 8) left1 = Math.min(left1, x0 + (x1 - x0) * 0.28);
    if (left1 - x0 < TMIN + 8) left1 = x0 + TMIN + 8;
    if (x1 - right0 < TMIN + 8) right0 = Math.max(right0, x1 - (x1 - x0) * 0.28);
    if (x1 - right0 < TMIN + 8) right0 = x1 - TMIN - 8;
    if (right0 < left1 + 8) { const mid = (x0 + x1) / 2; left1 = mid - 4; right0 = mid + 4; }
    const L: TBtn[] = [];
    const add = (id: string, k: string, l: string, x: number, y: number, r: number): void => { L.push({ id, k, l, x, y, r }); };
    if (!playT()) {
      if (scene === "cine" || ((scene === "top" || scene === "side") && ov === "dialog")) {
        const r2 = Math.max(TMIN / 2, Math.min(24, (x1 - x0) * 0.06));
        add("skip", "Tab", "Saltar", Math.min(x1 - r2, (ox / dpr) + (W * K) / dpr + r2 + 8), y0 + r2, r2);
      }
      const jr0 = Math.max(TMIN / 2, Math.min(52, Math.min(left1 - x0, y1 - y0) * 0.42));
      return { jx: x0 + jr0, jy: y1 - jr0, jr: jr0, x0, y0, x1, y1, L };
    }
    const side = scene === "side";
    const pr = Math.max(TMIN / 2, Math.min(24, Math.min(left1 - x0, y0 + 80 - y0) * 0.35));
    add("p", "KeyP", "Pausa", left1 - pr, y0 + pr, pr);
    const items: { id: string; k: string; l: string; pri: number }[] = [];
    items.push({ id: "atk", k: "KeyJ", l: "Atacar", pri: 2 });
    if (side || has("ermitano")) items.push({ id: "jmp", k: "Space", l: side ? "Salto" : "Dash", pri: 1 });
    items.push({ id: "sh", k: "KeyK", l: "Tantar", pri: 1 });
    if (side) { if (has("ermitano")) items.push({ id: "dsh", k: "ShiftLeft", l: "Dash", pri: 1 }); }
    else { items.push({ id: "rv", k: "KeyR", l: "Revivir", pri: 1 }); items.push({ id: "e", k: "KeyE", l: "Hablar", pri: 1 }); items.push({ id: "f", k: "KeyF", l: "Abrir", pri: 0 }); items.push({ id: "g", k: "KeyG", l: "Cosechar", pri: 0 }); }
    items.push({ id: "q", k: "KeyQ", l: "Arma", pri: 0 });
    if (amu()) items.push({ id: "pal", k: "KeyV", l: "Paloma", pri: 0 });
    items.push({ id: "r", k: "KeyZ", l: "Comer", pri: 0 });
    if (manRel() || side) items.push({ id: "rel", k: "KeyC", l: "Recargar", pri: 0 });
    if (side) items.push({ id: "x", k: "KeyX", l: "Soplo\ndel Sol", pri: 1 });
    const skipTut = scene === "top" && STAGES[stageI].id === "tut";
    let topR = y0 + pr * 2 + 8;
    if (skipTut) {
      const sr = Math.max(TMIN / 2, Math.min(24, Math.max(22, (x1 - right0) * 0.22)));
      add("skip", "Tab", "Saltar\ntutorial", right0 + sr, y0 + sr, sr);
      topR = Math.max(topR, y0 + sr * 2 + 8);
    }
    const colW = x1 - right0, colH = y1 - topR;
    const n = items.length, cols = colW >= TMIN * 2 + 10 ? 2 : 1, rows = Math.max(1, Math.ceil(n / cols));
    const gap = Math.max(4, Math.min(10, Math.min(colW, colH) * 0.04));
    let maxR = Math.min((colW - gap * (cols - 1)) / cols / 2, (colH - gap * (rows - 1)) / rows / 2);
    if (!(maxR > 0)) maxR = TMIN / 2;
    const r0 = Math.max(TMIN / 2, Math.min(36, maxR));
    const cellW = Math.min(colW / cols, r0 * 2 + gap), cellH = Math.min(colH / rows, r0 * 2 + gap);
    const gridH = rows * cellH - (cellH - r0 * 2) * 0.5;
    const gx0 = right0, gy0 = y1 - gridH;
    items.forEach((it, i) => {
      const row = rows - 1 - Math.floor(i / cols), col = cols === 1 ? 0 : (i % cols === 0 ? cols - 1 : 0);
      const rr = it.pri >= 2 ? Math.min(maxR, r0 * 1.12) : r0;
      const cx = gx0 + (col + 0.5) * cellW, cy = gy0 + (row + 0.5) * cellH;
      add(it.id, it.k, it.l, cx, cy, rr);
    });
    const joyTop = y0 + pr * 2 + 10;
    const jr = Math.max(TMIN / 2, Math.min(52, (left1 - x0) * 0.46, (y1 - joyTop) * 0.46));
    const jx = left1 - jr, jy = Math.min(y1 - jr - 2, Math.max(joyTop + jr, y1 - jr - 8));
    return { jx, jy, jr, x0, y0, x1, y1, L };
  }
  function tLayout(): TBtn[] { return touchUI().L; }
  function tCss(e: PointerEvent): number[] { const r = cv.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; }
  function tPress(e: PointerEvent): boolean {
    if (e.pointerType === "touch") touchOn = true;
    if (!touchOn || e.pointerType === "mouse") return false;
    if (vertical()) return true;
    const c = tCss(e), cx = c[0], cy = c[1], u = touchUI();
    for (const b of u.L) if (Math.hypot(cx - b.x, cy - b.y) < b.r * 1.2) { tDown[b.id] = { p: e.pointerId, k: b.k }; keys[b.k] = true; hit[b.k] = true; try { cv.setPointerCapture(e.pointerId); } catch (err) { /* */ } return true; }
    if (playT() && cx < Math.max(cssW * 0.45, u.jx + u.jr + 8) && cy > u.y0 && !tJ.on) { tJ.on = true; tJ.id = e.pointerId; tJ.bx = cx; tJ.by = cy; tJ.x = 0; tJ.y = 0; try { cv.setPointerCapture(e.pointerId); } catch (err) { /* */ } return true; }
    toNative(e); mClick = true; return true; // toque normal: menús, diálogos, campamento
  }
  function tMove(e: PointerEvent): void {
    if (!tJ.on || e.pointerId !== tJ.id) return;
    const c = tCss(e), RJ = touchUI().jr; let dx = c[0] - tJ.bx, dy = c[1] - tJ.by; const d = Math.hypot(dx, dy);
    if (d > RJ) { tJ.bx += (dx / d) * (d - RJ); tJ.by += (dy / d) * (d - RJ); dx = (dx / d) * RJ; dy = (dy / d) * RJ; }
    tJ.x = dx / RJ; tJ.y = dy / RJ;
  }
  function tRelease(e: PointerEvent): void {
    if (tJ.on && e.pointerId === tJ.id) { tJ.on = false; tJ.x = 0; tJ.y = 0; }
    for (const id of Object.keys(tDown)) if (tDown[id].p === e.pointerId) { keys[tDown[id].k] = false; delete tDown[id]; }
  }
  function drawTouch(): void {
    dc.setTransform(dpr, 0, 0, dpr, 0, 0); dc.imageSmoothingEnabled = false;
    const u = touchUI();
    const labFit = (lines: string[], x: number, y: number, c: string, maxW: number, maxH: number): void => {
      const ims = lines.map((t: string) => timg(t, c, 8));
      let tw0 = 1, th0 = 0;
      ims.forEach((im: HTMLCanvasElement, i: number) => { tw0 = Math.max(tw0, im.width); th0 += im.height + (i ? 2 : 0); });
      const q = Math.min(1, maxW / tw0, maxH / Math.max(1, th0));
      let yy = y - (th0 * q) / 2;
      ims.forEach((im: HTMLCanvasElement) => {
        const w2 = im.width * q, h2 = im.height * q;
        dc.drawImage(im, Math.round((x - w2 / 2) * dpr) / dpr, Math.round(yy * dpr) / dpr, w2, h2);
        yy += h2 + 2 * q;
      });
    };
    const ring = (x: number, y: number, r: number, on: boolean, hot: boolean): void => {
      dc.globalAlpha = on ? 0.85 : 0.5; dc.fillStyle = on ? "#b5201c" : "#100a08"; dc.beginPath(); dc.arc(x, y, r, 0, 6.283); dc.fill();
      dc.lineWidth = hot ? 3 : 2; dc.strokeStyle = hot ? "#ffd21a" : "#8a5a2a"; dc.stroke(); dc.globalAlpha = on ? 1 : 0.75;
      const n = Math.max(6, Math.round(r / 5)) * 2, dd = Math.max(1.2, Math.min(2.2, r / 18));
      for (let i = 0; i < n; i++) { const a = (i / n) * 6.283, px = x + Math.cos(a) * (r - Math.min(5, r * 0.22)), py = y + Math.sin(a) * (r - Math.min(5, r * 0.22)); dc.fillStyle = i % 2 ? "#b5201c" : "#ffd21a"; dc.beginPath(); dc.moveTo(px, py - dd); dc.lineTo(px + dd, py); dc.lineTo(px, py + dd); dc.lineTo(px - dd, py); dc.fill(); }
      dc.globalAlpha = 1;
    };
    if (vertical()) {
      dc.fillStyle = "#0e0a08"; dc.fillRect(0, 0, cssW, cssH); const cx = (u.x0 + u.x1) / 2, cy = (u.y0 + u.y1) / 2, t = performance.now() / 1000;
      dc.save(); dc.translate(cx, cy - 50); dc.rotate(Math.sin(t * 2) > 0 ? -Math.PI / 2 : 0); dc.strokeStyle = "#ffd21a"; dc.lineWidth = 3; dc.strokeRect(-16, -28, 32, 56); dc.fillStyle = "#b5201c"; dc.fillRect(-4, 20, 8, 3); dc.restore();
      labFit(["Gira tu celular"], cx, cy + 16, "#ffd27a", u.x1 - u.x0, 28);
      labFit(["El juego se juega en horizontal"], cx, cy + 46, "#c9b48c", u.x1 - u.x0, 22);
      return;
    }
    if (playT()) {
      const bx = tJ.on ? tJ.bx : u.jx, by = tJ.on ? tJ.by : u.jy, jr = u.jr;
      ring(bx, by, jr, false, false);
      const kn = Math.max(8, jr * 0.42);
      dc.globalAlpha = tJ.on ? 0.95 : 0.6; dc.fillStyle = "#b5201c"; dc.beginPath(); dc.arc(bx + tJ.x * jr, by + tJ.y * jr, kn, 0, 6.283); dc.fill(); dc.strokeStyle = "#ffd21a"; dc.lineWidth = 2; dc.stroke(); dc.globalAlpha = 1;
      if (!tJ.on) labFit(["Mover"], bx, by + jr * 0.55, "#c9b48c", jr * 1.5, Math.max(10, jr * 0.35));
    }
    const hid = playT() && STAGES[stageI].id === "tut" && tutStep < TUTB.length && TUTB[tutStep] ? TUTB[tutStep] : hlT > 0 ? hlB : "";
    if (hid) {
      const t = performance.now() / 1000, pu = 0.5 + 0.5 * Math.sin(t * 7); let hx = -1, hy = 0, hr = 0;
      if (hid === "joy" && playT()) { hx = tJ.on ? tJ.bx : u.jx; hy = tJ.on ? tJ.by : u.jy; hr = u.jr; } else for (const b of u.L) if (b.id === hid) { hx = b.x; hy = b.y; hr = b.r; }
      if (hx >= 0) {
        dc.strokeStyle = `rgba(255,230,90,${0.5 + pu * 0.5})`; dc.lineWidth = 3; dc.beginPath(); dc.arc(hx, hy, hr + 5 + pu * 7, 0, 6.283); dc.stroke();
        const ax = hx < cssW / 2 ? 1 : -1, d0 = hr + 16 + pu * 8, a = ax > 0 ? -0.785 : -2.36, px = hx + Math.cos(a) * d0, py = hy + Math.sin(a) * d0;
        dc.save(); dc.translate(px, py); dc.rotate(a + Math.PI); dc.fillStyle = "#ffd21a"; dc.strokeStyle = "#100a08"; dc.lineWidth = 2; dc.beginPath(); dc.moveTo(0, 0); dc.lineTo(-14, -9); dc.lineTo(-14, -4); dc.lineTo(-26, -4); dc.lineTo(-26, 4); dc.lineTo(-14, 4); dc.lineTo(-14, 9); dc.closePath(); dc.stroke(); dc.fill(); dc.restore();
      }
    }
    for (const b of u.L) {
      ring(b.x, b.y, b.r, !!tDown[b.id], (b.id === "x" && sunReady) || b.id === hid);
      const pad = Math.max(4, b.r * 0.28);
      labFit(b.l.split("\n"), b.x, b.y, "#f4ead8", (b.r - pad) * 2, (b.r - pad) * 2);
    }
  }

  // ---------- escala entera con bandas negras ----------
  let K = 2, ox = 0, oy = 0, dpr = 1;
  function visSpan(): { w: number; h: number } {
    const ww = Math.max(1, window.innerWidth || 0), wh = Math.max(1, window.innerHeight || 0);
    const vv = window.visualViewport, vvw = vv && vv.width ? vv.width : ww, vvh = vv && vv.height ? vv.height : wh;
    const cw = Math.max(1, document.documentElement.clientWidth || ww), ch = Math.max(1, document.documentElement.clientHeight || wh);
    let sw = ww, sh = wh;
    try {
      if (screen && screen.width && screen.height) {
        const a = screen.width, b = screen.height;
        if (ww >= wh) { sw = Math.max(a, b); sh = Math.min(a, b); } else { sw = Math.min(a, b); sh = Math.max(a, b); }
      }
    } catch (err) { /* */ }
    return { w: Math.max(1, Math.min(ww, vvw, cw, sw)), h: Math.max(1, Math.min(wh, vvh, ch, sh)) };
  }
  function visBox(): { w: number; h: number } {
    const s2 = visSpan(), vv = window.visualViewport, vl = vv ? vv.offsetLeft : 0, vt = vv ? vv.offsetTop : 0, r = box.getBoundingClientRect();
    return { w: Math.max(1, s2.w - Math.max(0, r.left - vl)), h: Math.max(1, s2.h - Math.max(0, r.top - vt)) };
  }
  function rightSafe(): number { return Math.max(48, cssW * 0.06); }
  function isTight(a: { w: number; h: number }): boolean {
    try { if (window.matchMedia && window.matchMedia("(pointer: coarse), (hover: none)").matches) return true; } catch (err) { /* */ }
    if (touchOn) return true;
    return a.h < 400 && a.w >= a.h;
  }
  function lockPage(): void {
    const html = document.documentElement, bd = document.body;
    html.style.overflow = "hidden"; bd.style.overflow = "hidden"; html.style.overscrollBehavior = "none"; bd.style.overscrollBehavior = "none";
  }
  function resize(): void {
    lockPage();
    dpr = window.devicePixelRatio || 1;
    const a = visBox(), tight = isTight(a);
    if (tight) { box.style.width = Math.floor(a.w) + "px"; box.style.height = Math.floor(a.h) + "px"; box.style.maxHeight = Math.floor(a.h) + "px"; box.style.minHeight = "0px"; box.style.overflow = "hidden"; }
    const r = box.getBoundingClientRect();
    cssW = Math.max(1, tight ? a.w : r.width); cssH = Math.max(1, tight ? a.h : r.height);
    cv.width = Math.max(W, Math.floor(cssW * dpr)); cv.height = Math.max(H, Math.floor(cssH * dpr));
    const ins = safeInsets(), gut = useTouchGutters(), need = gut ? touchNeed() : { l: 0, r: 0 }, rs = gut ? rightSafe() : 0;
    const innerW = Math.max(80, cssW - ins.l - ins.r - rs - need.l - need.r), innerH = Math.max(80, cssH - ins.t - ins.b);
    const fit = Math.min((gut ? innerW * dpr : cv.width) / W, (gut ? innerH * dpr : cv.height) / H);
    K = tight || gut ? fit : (fit >= 1 ? Math.floor(fit) : fit);
    if (gut) {
      ox = Math.floor((ins.l + need.l) * dpr + (innerW * dpr - W * K) / 2);
      oy = Math.floor(ins.t * dpr + (innerH * dpr - H * K) / 2);
    } else { ox = Math.floor((cv.width - W * K) / 2); oy = Math.floor((cv.height - H * K) / 2); }
  }
  const onVV = (): void => { resize(); };
  const onOrient = (): void => { resize(); setTimeout(resize, 250); setTimeout(resize, 600); };
  function toNative(e: PointerEvent | WheelEvent | MouseEvent): void { const r = cv.getBoundingClientRect(); mx = ((e.clientX - r.left) * dpr - ox) / K; my = ((e.clientY - r.top) * dpr - oy) / K; }
  const onKD = (e: KeyboardEvent): void => { if (["ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "Space", "Tab", "Backspace"].indexOf(e.code) >= 0) e.preventDefault(); ensureAudio(); if (!e.repeat) hit[e.code] = true; keys[e.code] = true; };
  const onKU = (e: KeyboardEvent): void => { keys[e.code] = false; };
  const onPD = (e: PointerEvent): void => { e.preventDefault(); ensureAudio(); try { cv.focus(); } catch (err) { /* */ } if (tPress(e)) return; toNative(e); if (e.button === 2) mR = true; else { mL = true; mClick = true; } };
  const onPU = (e: PointerEvent): void => { tRelease(e); if (e.button === 2) mR = false; else mL = false; };
  const onPM = (e: PointerEvent): void => { tMove(e); if (e.pointerType !== "mouse" && touchOn) return; toNative(e); if (e.pointerType === "mouse") mUsed = 2; };
  const noTouch = (e: Event): void => { e.preventDefault(); };
  const onWh = (e: WheelEvent): void => { if (scene === "top" || scene === "side") { e.preventDefault(); wheel = Math.sign(e.deltaY); } };
  const onBlur = (): void => { for (const k in keys) keys[k] = false; mL = false; mR = false; if ((scene === "top" || scene === "side") && ov === "") { ov = "pause"; menuSel = 0; } };
  const noCtx = (e: Event): void => e.preventDefault();
  window.addEventListener("keydown", onKD); window.addEventListener("keyup", onKU); window.addEventListener("blur", onBlur); window.addEventListener("resize", resize); window.addEventListener("orientationchange", onOrient); window.addEventListener("scroll", onVV); if (window.visualViewport) { window.visualViewport.addEventListener("resize", onVV); window.visualViewport.addEventListener("scroll", onVV); }
  cv.addEventListener("pointerdown", onPD); window.addEventListener("pointerup", onPU); cv.addEventListener("pointermove", onPM); cv.addEventListener("wheel", onWh, { passive: false }); cv.addEventListener("contextmenu", noCtx);
  window.addEventListener("pointercancel", onPU); cv.addEventListener("touchstart", noTouch, { passive: false }); cv.addEventListener("touchmove", noTouch, { passive: false }); cv.addEventListener("gesturestart", noTouch); cv.addEventListener("selectstart", noTouch);
  let ro: ResizeObserver | null = null; if (typeof ResizeObserver !== "undefined") { ro = new ResizeObserver(() => resize()); ro.observe(box); }
  resize();
  let alive = true, raf = 0, last = performance.now();
  function frame(now: number): void {
    if (!alive) return;
    const dt = Math.min(0.05, Math.max(0, (now - last) / 1000)); last = now;
    try {
      if (vertical()) { /* en vertical el juego espera */ } else if (stop > 0) stop -= dt; else update(dt);
      if (mUsed > 0 && scene !== "top" && scene !== "side") mUsed = 2;
      music(dt); render();
    } catch (err) { console.error(err); }
    for (const k in hit) hit[k] = false; mClick = false; wheel = 0;
    raf = requestAnimationFrame(frame);
  }
  raf = requestAnimationFrame(frame);
  const api = { nl: () => ({ n: nlN, plan: nlPlan, ambs: ambs.map((a: AmbS) => ({ n: a.d.n, st: a.st, wave: a.wave, cnt: a.cnt, alive: a.ents.filter((e: Ent) => !e.dead).length, pend: a.pend.length, chunks: a.chunks.length, r: a.d.r, zone: a.d.zone })), cage: cageG, ready: nlReady() }), map: () => ({ M: Array.from(M), MW, MH, ex: [exitX, exitY], npcs: npcs.map((n: Npc) => [n.x, n.y, n.k]), logs: logs, isl: isl, cages: cages, chs: chs, ls: lastSafe, sw: sw, arena: { st: arena.st, x: arena.x, y: arena.y, n: arena.wave.length } }), state: () => ({ scene, ov, stageI, hp: R.hp, time: R.time, ents: ents.length, iw: iw.hp, tutStep, pend: tutPend, exitOpen, feas: feas.map((f: Fea) => f.done), lvl: R.lvl, birds: R.birds.slice() }), go: (i: number) => { R = preset(i); goStage(i); }, P, feas: () => feas, warp: (x: number, y: number) => { P.x = x; P.y = y; }, R: () => R, ents: () => ents, npcs: () => npcs, done: () => completeStage(), iw: () => iw, iwp: () => ({ pos: iwPos, tgt: iwTgt, bar2T }), camp: () => ({ campNew, offers, campSel }), dove: () => callDove(), touch: () => tLayout().map((b: TBtn) => b.id), touchLay: () => { const u = touchUI(); return { jx: u.jx, jy: u.jy, jr: u.jr, x0: u.x0, y0: u.y0, x1: u.x1, y1: u.y1, cssW, cssH, rs: rightSafe(), gx: ox / dpr, gy: oy / dpr, gw: (W * K) / dpr, gh: (H * K) / dpr, btns: u.L.map((b: TBtn) => ({ id: b.id, l: b.l, x: b.x, y: b.y, r: b.r })) }; }, setTouch: (v: boolean) => { touchOn = v; resize(); }, tut: (n: number) => { tutStep = n; }, tutGo: (n: number) => { tutGo(n); }, tutSkip: () => { tutSkip(); }, clearOv: () => { ov = "" as Ov; bannerT = 0; bigT = 0; }, cineSt: () => ({ cineId, cineI, lineI, lineT, t: cine[cineI] && cine[cineI].L[lineI] ? cine[cineI].L[lineI].t : "", amuFly, amuDone, amuFlash, amu: amu(), collar: doveCollarVis() }), cineTo: (si: number, li: number) => { cineI = si; lineI = li; cineT = 1; const ln = cine[si] && cine[si].L[li]; lineT = ln ? ln.t.length / 45 + 1 : 0; syncAmuCine(); }, sun: () => { sun = 99; }, hl: () => (hlT > 0 ? hlB : ""), msg: () => ({ banner, bannerT, q: sayQs.map((q: [string, number]) => q[0]) }), mouse: () => mUsed, codexK: () => codexK, pend: () => pendLv, setPend: (n: number) => { pendLv = n; }, debug: DEBUG };
  if (DEBUG) (window as unknown as { __etsa?: unknown }).__etsa = api;
  return () => {
    alive = false; cancelAnimationFrame(raf);
    window.removeEventListener("keydown", onKD); window.removeEventListener("keyup", onKU); window.removeEventListener("blur", onBlur); window.removeEventListener("resize", resize); window.removeEventListener("orientationchange", onOrient); if (window.visualViewport) { window.visualViewport.removeEventListener("resize", onVV); window.visualViewport.removeEventListener("scroll", onVV); }
    cv.removeEventListener("pointerdown", onPD); window.removeEventListener("pointerup", onPU); cv.removeEventListener("pointermove", onPM); cv.removeEventListener("wheel", onWh); cv.removeEventListener("contextmenu", noCtx);
    window.removeEventListener("pointercancel", onPU); cv.removeEventListener("touchstart", noTouch); cv.removeEventListener("touchmove", noTouch); cv.removeEventListener("gesturestart", noTouch); cv.removeEventListener("selectstart", noTouch);
    if (ro) ro.disconnect();
    try { if (ac) void ac.close(); } catch (err) { /* */ }
  };
}

export default function App() {
  const theme = useGrokTheme();
  const ref = useRef<HTMLCanvasElement>(null);
  const boxRef = useRef<HTMLDivElement>(null);
  useEffect(() => {
    const c = ref.current, b = boxRef.current;
    if (!c || !b) return;
    return createGame(c, b);
  }, []);
  return (
    <div ref={boxRef} style={{ width: "100%", height: "100dvh", maxHeight: "100dvh", minHeight: 0, boxSizing: "border-box", background: theme.kind === "dark" ? "#000" : "#000", overflow: "hidden", touchAction: "none", overscrollBehavior: "none", userSelect: "none", WebkitUserSelect: "none", WebkitTouchCallout: "none" }}>
      <canvas ref={ref} tabIndex={0} aria-label="Etsa y el demonio Iwia" style={{ display: "block", width: "100%", height: "100%", touchAction: "none", outline: "none", userSelect: "none", WebkitUserSelect: "none", WebkitTouchCallout: "none", WebkitTapHighlightColor: "transparent", imageRendering: "pixelated", cursor: "crosshair" }} />
    </div>
  );
}


