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
// Kablo: tabanın altındaki oluktan girer, kolonun içinden çıkar, iki kancanın arasından
//        USB-C portuna bağlanır.
//
// Kullanım: openscad -D 'part="cradle"' -o cradle.stl xiaomi17tpro_masaustu_tutucu.scad

part       = "assembly";  // "base", "column", "cradle", "assembly"
tilt       = 15;          // telefonun geriye yatış açısı (derece)
column_top = 80;          // iç borunun üst yüksekliği (69-95 arası ayarlanır)

$fn = 48;

// ---------- Telefon: Xiaomi 17T Pro 162.2 x 77.5 x 8.25 mm ----------
phone_w = 77.5;
phone_t = 8.25;
fit     = 1.0;            // oynama payı (kılıflıysa 2-3 yap)
W = phone_w + fit;
T = phone_t + fit;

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
hinge_l = 20;
bolt_d  = 4.4;
hub_d   = 30;             // yuvarlak menteşe çapı
pivot_z = column_top + 26;

// ---------- Taban ----------
base_w  = 130;
base_d  = 110;
base_t  = 18;
base_rc = 22;             // yatayda köşe yarıçapı
base_er = 5;              // üst/alt kenar yuvarlama
rim     = 6;              // tepsi kenar genişliği
tray_d  = 4;              // tepsi çukurluğu
well_x  = 76;             // kulaklık çukuru
well_y0 = 6;
well_y1 = 46;
well_d  = 9;
well_r  = 8;
base_floor = base_t - tray_d;
col_y   = -22;            // kolonun tabandaki yeri (arkaya kaymış)

// ---------- Kolon ----------
sleeve_od   = 30;
sleeve_id   = 22;
sleeve_top  = 55;
tube_od     = 20;
tube_id     = 14;
tube_bottom = 25;
cable_d     = 12;
fillet_r    = 6;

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
module cradle() {
    difference() {
        union() {
            // arka plaka (köşeleri ve kenarları yuvarlatılmış)
            hull()
                for (x = [-(W/2+wall)+plate_r, (W/2+wall)-plate_r],
                     z = [plate_r, plate_h-plate_r])
                    translate([x, -plate_t/2, z]) rotate([90, 0, 0])
                        rotate_extrude($fn=48)
                            translate([plate_r-plate_t/2, 0]) circle(plate_t/2, $fn=24);
            // iki alt kanca
            for (s = [-1, 1]) {
                x0 = s > 0 ? W/2+wall-cup_w : -(W/2+wall);
                xw = s > 0 ? W/2 : -(W/2+wall);
                translate([x0, -plate_t, 0]) rbox([cup_w, T+lip+plate_t, shelf_t], edge_r);
                translate([x0, T, 0])        rbox([cup_w, lip, lip_h], edge_r);
                translate([xw, -plate_t, 0]) rbox([wall, T+lip+plate_t, cup_wall_h], edge_r);
            }
            // menteşe boynu + silindir
            translate([-hinge_l/2, kn_y, 3])
                rbox([hinge_l, -plate_t-kn_y+0.5, kn_z+8], edge_r);
            translate([-hinge_l/2, kn_y, kn_z])
                rotate([0, 90, 0]) cylinder(r=hinge_r, h=hinge_l);
        }
        translate([-hinge_l/2-1, kn_y, kn_z])
            rotate([0, 90, 0]) cylinder(d=bolt_d, h=hinge_l+2);
    }
}

// =============== TABAN ===============
module clamp_add() {
    for (s = [-1, 1])
        translate([12, s > 0 ? 0 : -8, base_floor-1])
            rbox([12, 8, sleeve_top-base_floor+1], 2);
}
module clamp_cut() {
    translate([10, -0.5, base_floor]) cube([20, 1, sleeve_top]);
    translate([18, 0, sleeve_top-14]) rotate([90, 0, 0]) cylinder(d=bolt_d, h=30, center=true);
    translate([18, -8, sleeve_top-14]) rotate([-90, 0, 0]) cylinder(r=4.3, h=3.4, $fn=6);
    translate([18,  8, sleeve_top-14]) rotate([ 90, 0, 0]) cylinder(r=4.3, h=3.4, $fn=6);
}

module base() {
    tray_r = base_rc - rim;
    difference() {
        union() {
            difference() {
                rounded_slab(base_w, base_d, base_t, base_rc, base_er);
                // tepsi çukuru (kenarlı)
                hull()
                    for (x = [-(base_w/2-rim-tray_r), base_w/2-rim-tray_r],
                         y = [-(base_d/2-rim-tray_r), base_d/2-rim-tray_r])
                        translate([x, y, base_floor]) cylinder(r=tray_r, h=tray_d+1);
                // kulaklık çukuru (tepsinin ön tarafı)
                hull()
                    for (x = [-well_x/2+well_r, well_x/2-well_r],
                         y = [well_y0+well_r, well_y1-well_r])
                        translate([x, y, base_floor-well_d])
                            cylinder(r=well_r, h=well_d+1);
                // kablo olukları (alt yüzde, kolon deliğinden arka kenara)
                translate([-6, -base_d/2-1, -1]) cube([12, col_y+base_d/2+1, 7]);
            }
            translate([0, col_y, 0]) {
                cylinder(d=sleeve_od, h=sleeve_top);
                translate([0, 0, base_floor-0.01])
                    rotate_extrude($fn=48)
                        difference() {
                            translate([sleeve_od/2-0.01, 0]) square([fillet_r+0.01, fillet_r]);
                            translate([sleeve_od/2+fillet_r, fillet_r]) circle(fillet_r, $fn=32);
                        }
                rotate([0, 0, -90]) clamp_add();   // kelepçe arkada
            }
        }
        translate([0, col_y, 0]) {
            translate([0, 0, base_floor]) cylinder(d=sleeve_id, h=sleeve_top);
            translate([0, 0, -1]) cylinder(d=cable_d, h=base_floor+2);
            rotate([0, 0, -90]) clamp_cut();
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
            translate([-17, -7, column_top]) rbox([34, 8, 8], 1.5);
            for (s = [-1, 1]) {
                // kulak sapı
                translate([s > 0 ? 11 : -17, -7, column_top]) rbox([6, 8, 26], 2);
                // yuvarlak menteşe diski
                translate([s*14, 0, pivot_z]) rotate([0, 90, 0])
                    hull() rotate_extrude($fn=64) translate([hub_d/2-3, 0]) circle(3, $fn=24);
            }
        }
        // kablo kanalı
        translate([0, 0, tube_bottom-1]) cylinder(d=tube_id, h=column_top-tube_bottom+10);
        // menteşe cıvatası + somun yuvaları
        translate([0, 0, pivot_z]) rotate([0, 90, 0]) cylinder(d=bolt_d, h=60, center=true);
        for (s = [-1, 1])
            translate([s*15.3, 0, pivot_z]) rotate([0, 90, 0])
                cylinder(r=4.3, h=5, $fn=6, center=true);
    }
}

// =============== MONTAJ ===============
module assembly() {
    base();
    translate([0, col_y, 0]) {
        column();
        translate([0, 0, pivot_z]) rotate([tilt, 0, 0])
            translate([0, -kn_y, -kn_z]) cradle();
    }
}

if (part == "base")          base();
else if (part == "column")   column();
else if (part == "cradle")   cradle();
else if (part == "assembly") assembly();
