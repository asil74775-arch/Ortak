// Xiaomi 17T Pro - ayarlanabilir masaüstü telefon tutucu (parametrik)
// Referans görsele benzer: tepsi kenarlı yuvarlak taban, ince sürgülü kolon, yuvarlak menteşe,
// alt köşelerde iki kanca olan düz arka plaka. Ek olarak tabanda kulaklık çukuru var.
// Birim: mm. X = genişlik, Y = derinlik (+Y = ön, ekran kullanıcıya bakar), Z = yukarı.
//
// Parçalar:
//   "base"     -> tepsi kenarlı taban + kulaklık çukuru + kolon yuvası + kelepçe  [yatay basılır]
//   "column"   -> sürgülü iç boru + yuvarlak menteşe başlığı                      [dik basılır]
//   "cradle"   -> telefon yuvası (plaka + iki alt kanca)                          [olduğu gibi basılır]
//   "assembly" -> montajlı önizleme
//
// Yükseklik: iç boru dış kolona kayar, arkadaki M4 kelepçe cıvatasıyla sabitlenir.
// Açı: yuva menteşede M4 cıvata + somun ile sürtünmeyle tutulur.
// Kablo: tabanın arkasındaki açık kanaldan kolona girer, kolonun içinden çıkar, iki kancanın arasından
//        USB-C portuna bağlanır.
//
// Kullanım: openscad -D 'part="cradle"' -o cradle.stl xiaomi17tpro_masaustu_tutucu.scad

part       = "assembly";  // "base", "column", "cradle", "screws", "assembly"
tilt       = 15;          // telefonun geriye yatış açısı (derece)
show_screws = true;       // montaj önizlemesinde vidaları göster
column_top = 80;          // iç borunun üst yüksekliği (74-100 arası ayarlanır)

$fn = 48;

// ---------- Telefon: Xiaomi 17T Pro 162.2 x 77.5 x 8.25 mm ----------
phone_w = 77.5;           // telefon (bilgi amaçlı)
phone_t = 8.25;
slot_w  = 85;             // yuva iç genişliği: 8.5 cm (kılıflı telefon da girer)
slot_t  = 12;             // yuva iç derinliği, öne doğru: 1.2 cm
W = slot_w;
T = slot_t;

// ---------- Yuva ----------
wall        = 3;
plate_t     = 3;
plate_h     = 100;        // kamera çıkıntısına temas etmesin diye kısa
plate_r     = 10;         // plaka köşe yarıçapı
shelf_t     = 4;
lip         = 3;
lip_h       = 12;         // kancanın ön dudak yüksekliği
cup_w       = 22;         // her kancanın genişliği (aradaki boşluk kablo için)
cup_wall_h  = 28;         // kancanın yan duvar yüksekliği
edge_r      = 1.4;

// ---------- Menteşe ----------
kn_y    = -20;            // yuva yerel koordinatı (plakanın arkasında)
kn_z    = 12;
hinge_r = 6;
hinge_l = 16;
bolt_d  = 4.4;
hub_d   = 24;             // yuvarlak menteşe çapı
pivot_z = column_top + 26;

// ---------- Taban ----------
base_w  = 130;
base_d  = 138;            // ön tarafa uzatıldı (arka kenar -55'te kaldı)
base_cy = 14;             // levhanın Y merkezi
base_t  = 18;
base_rc = 22;             // yatayda köşe yarıçapı
base_er = 5;              // üst/alt kenar yuvarlama
rim     = 6;              // tepsi kenar genişliği
tray_d  = 4;              // tepsi çukurluğu
// Kulaklık: 7 x 5.5 cm -> taban 72 (yan) x 57 (ön-arka) mm, kenarlar eğimli
well_x  = 84;             // üst açıklık, yan (72 + 2*6)
well_y0 = 2;
well_y1 = 71;             // üst açıklık, öne doğru (57 + 2*6 = 69 mm)
well_d  = 9;
well_r  = 8;              // üst köşe yarıçapı
well_inset = 6;           // taban, kenarlardan bu kadar içeride (eğimli, yumuşak geçiş)
cc_r    = 6;              // kablo kanalı yarıçapı (genişlik 12 mm)
base_floor = base_t - tray_d;
col_y   = -22;            // kolonun tabandaki yeri (arkaya kaymış)

// ---------- Kolon ----------
sleeve_r0   = 14;         // dış kolonun tabandaki yarıçapı (aşağı doğru kalınlaşır)
sleeve_r1   = 11.25;      // dış kolonun üstteki yarıçapı (çap 22.5)
sleeve_id   = 16.7;        // iç boru 16.0 -> yan başına 0.35 mm boşluk (kayar ama sallanmaz; kelepçe de sıkar)
sleeve_top  = 58;
tube_od     = 16;         // ince iç boru (duvar 2.75 mm, bükülmeye dayanıklı)
tube_id     = 10.5;
tube_len    = 60;
tube_bottom = column_top - tube_len;
cable_d     = 12;
fillet_r    = 6;
plate_rb    = 4;          // plaka alt köşe yarıçapı
plate_rt    = 14;         // plaka üst köşe yarıçapı

// =============== YARDIMCI ===============
module rbox(size, r) {
    hull()
        for (x = [r, size[0]-r], y = [r, size[1]-r], z = [r, size[2]-r])
            translate([x, y, z]) sphere(r, $fn=24);
}

module rounded_slab(w, d, t, rc, er) {
    hull()
        for (x = [-(w/2-rc), w/2-rc], y = [-(d/2-rc), d/2-rc], z = [er, t-er])
            translate([x, y, z])
                rotate_extrude($fn=48) translate([rc-er, 0]) circle(er, $fn=24);
}

// =============== YUVA (yerel koordinat, telefon dik) ===============
module cup() {   // +X taraftaki kanca; -X için mirror ile çevrilir
    xin = W/2 + wall - cup_w;
    difference() {
        translate([xin, -plate_t, 0])
            rbox([cup_w, T+lip+plate_t, cup_wall_h], 3.2);
        // telefon köşe cebi
        translate([xin-1, 0, shelf_t]) cube([W/2-xin+1, T, 60]);
        // ön dudağı alçalt
        translate([xin-1, T, lip_h]) cube([W/2-xin+1, lip+1, 60]);
    }
}

module cradle() {
    xo = W/2 + wall;
    difference() {
        union() {
            // arka plaka (alt köşeler dar, üst köşeler geniş yuvarlak)
            hull()
                for (c = [[-xo+plate_rb, plate_rb, plate_rb], [xo-plate_rb, plate_rb, plate_rb],
                          [-xo+plate_rt, plate_h-plate_rt, plate_rt], [xo-plate_rt, plate_h-plate_rt, plate_rt]])
                    translate([c[0], -plate_t/2, c[1]]) rotate([90, 0, 0])
                        rotate_extrude($fn=48)
                            translate([c[2]-plate_t/2, 0]) circle(plate_t/2, $fn=24);
            // iki alt kanca
            cup();
            mirror([1, 0, 0]) cup();
            // menteşe boynu + silindir
            translate([-hinge_l/2, kn_y, 3])
                rbox([hinge_l, -plate_t-kn_y+0.5, kn_z+8], edge_r);
            translate([-hinge_l/2, kn_y, kn_z])
                rotate([0, 90, 0]) cylinder(r=hinge_r, h=hinge_l);
        }
        // kaydırmaz ped yeri (0.8 mm, silikon/keçe yapıştırılır)
        hull()
            for (z = [45, 75])
                translate([0, 0.1, z]) rotate([90, 0, 0]) cylinder(r=20, h=0.9);
        translate([-hinge_l/2-1, kn_y, kn_z])
            rotate([0, 90, 0]) cylinder(d=bolt_d, h=hinge_l+2);
    }
}

// =============== TABAN ===============
module clamp_add() {
    for (s = [-1, 1])
        translate([8, s > 0 ? 0 : -7, base_floor-1])
            rbox([10, 7, sleeve_top-base_floor+1], 2);
}
module clamp_cut() {
    translate([7, -0.5, base_floor]) cube([14, 1, sleeve_top]);
    translate([13.5, 0, sleeve_top-14]) rotate([90, 0, 0]) cylinder(d=bolt_d, h=30, center=true);
    translate([13.5, -7, sleeve_top-14]) rotate([-90, 0, 0]) cylinder(r=4.3, h=3.4, $fn=6);
    translate([13.5,  7, sleeve_top-14]) rotate([ 90, 0, 0]) cylinder(r=4.3, h=3.4, $fn=6);
}

module base() {
    tray_r = base_rc - rim;
    difference() {
        union() {
            difference() {
                translate([0, base_cy, 0]) rounded_slab(base_w, base_d, base_t, base_rc, base_er);
                // tepsi çukuru (kenarlı)
                hull()
                    for (x = [-(base_w/2-rim-tray_r), base_w/2-rim-tray_r],
                         y = [-(base_d/2-rim-tray_r)+base_cy, base_d/2-rim-tray_r+base_cy])
                        translate([x, y, base_floor]) cylinder(r=tray_r, h=tray_d+1);
                // kulaklık çukuru (tepsinin ön tarafı)
                // eğimli kase: tepsi tabanından yumuşakça inip yuvarlak tabana oturur
                hull() {
                    for (x = [-well_x/2+well_r, well_x/2-well_r],
                         y = [well_y0+well_r, well_y1-well_r])
                        translate([x, y, base_floor-0.01]) cylinder(r=well_r, h=2);
                    for (x = [-well_x/2+well_inset+4, well_x/2-well_inset-4],
                         y = [well_y0+well_inset+4, well_y1-well_inset-4])
                        translate([x, y, base_floor-well_d+4]) sphere(4, $fn=32);
                }
            }
            translate([0, col_y, 0]) {
                rotate_extrude($fn=64)
                    polygon([[0, 0], [sleeve_r0, 0], [sleeve_r1, sleeve_top], [0, sleeve_top]]);
                translate([0, 0, base_floor-0.01])
                    rotate_extrude($fn=64)
                        difference() {
                            translate([sleeve_r0-1, 0]) square([fillet_r+1, fillet_r]);
                            translate([sleeve_r0+fillet_r, fillet_r]) circle(fillet_r, $fn=32);
                        }
                clamp_add();   // kelepçe sağ yanda (arka kablo kanalına yer kalsın)
            }
        }
        translate([0, col_y, 0]) {
            translate([0, 0, base_floor]) cylinder(d=sleeve_id, h=sleeve_top);
            translate([0, 0, -1]) cylinder(d=cable_d, h=base_floor+2);
            clamp_cut();
        }
        // kablo kanalı: tepsi tabanında, kolon yuvasının dibinden arka kenara (12 mm, yuvarlak taban)
        hull() {
            translate([0, col_y, base_floor+1]) sphere(cc_r, $fn=32);
            translate([0, -base_d/2+base_cy-3, base_floor+1]) sphere(cc_r, $fn=32);
        }
    }
}

// =============== KOLON + BAŞLIK ===============
module column() {
    difference() {
        union() {
            translate([0, 0, tube_bottom])
                cylinder(d=tube_od, h=column_top-tube_bottom);
            // başlık köprüsü
            translate([-14, -8, column_top]) rbox([28, 16, 8], 2);
            for (s = [-1, 1]) {
                // kulak sapı
                translate([s > 0 ? 9 : -14, -5, column_top]) rbox([5, 10, 26], 2);
                // yuvarlak menteşe diski
                translate([s*11.5, 0, pivot_z]) rotate([0, 90, 0])
                    hull() rotate_extrude($fn=64) translate([hub_d/2-2.5, 0]) circle(2.5, $fn=24);
            }
        }
        // kablo kanalı
        translate([0, 0, tube_bottom-1]) cylinder(d=tube_id, h=column_top-tube_bottom+10);
        // menteşe cıvatası + somun yuvaları
        translate([0, 0, pivot_z]) rotate([0, 90, 0]) cylinder(d=bolt_d, h=60, center=true);
        for (s = [-1, 1])
            translate([s*12.3, 0, pivot_z]) rotate([0, 90, 0])
                cylinder(r=4.3, h=4.4, $fn=6, center=true);
    }
}

// =============== VİDALAR (referans model, dişsiz) ===============
// Menteşe : 1 x M4x25 altı köşeli cıvata (DIN 933) + 1 x M4 somun
// Kelepçe : 1 x M4x12 altı köşeli cıvata + 1 x M4 somun
// Başlar/somunlar yuvalara gömülür (anahtar 7 mm). İstersen her cıvataya 1 pul (M4) ekle.
module bolt(len) {
    translate([0, 0, -2.8]) cylinder(d=7/cos(30), h=2.8, $fn=6);   // 7 mm anahtar, 2.8 mm baş
    cylinder(d=4, h=len, $fn=24);
}
module nut() {
    difference() {
        cylinder(d=7/cos(30), h=3.2, $fn=6);                        // M4 somun, 3.2 mm
        translate([0, 0, -1]) cylinder(d=4, h=5.4, $fn=24);
    }
}
module screws_installed() {
    // menteşe cıvatası (X ekseninde): baş -X yuvasında, somun +X yuvasında
    translate([-10.1, col_y, pivot_z]) rotate([0, 90, 0]) bolt(25);
    translate([ 10.1, col_y, pivot_z]) rotate([0, 90, 0]) nut();
    // kelepçe cıvatası (Y ekseninde): baş arka yuvada, somun ön yuvada
    translate([13.5, col_y-3.6, sleeve_top-14]) rotate([-90, 0, 0]) bolt(12);
    translate([13.5, col_y+3.6, sleeve_top-14]) rotate([-90, 0, 0]) nut();
}
module screws_set() {   // yan yana dizilmiş (STL çıktısı için)
    bolt(25);
    translate([14, 0, 0]) bolt(12);
    translate([28, 0, 0]) nut();
    translate([40, 0, 0]) nut();
}

// =============== MONTAJ ===============
module assembly() {
    base();
    translate([0, col_y, 0]) {
        column();
        translate([0, 0, pivot_z]) rotate([tilt, 0, 0])
            translate([0, -kn_y, -kn_z]) cradle();
    }
    if (show_screws) screws_installed();
}

if (part == "base")          base();
else if (part == "column")   column();
else if (part == "cradle")   cradle();
else if (part == "screws")   screws_set();
else if (part == "assembly") assembly();
