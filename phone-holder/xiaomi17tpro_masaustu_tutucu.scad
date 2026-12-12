// Xiaomi 17T Pro - yükseklik ve açı ayarlı masaüstü telefon tutucu (parametrik)
// Birim: mm. X = genişlik, Y = derinlik (+Y = ön, ekran kullanıcıya bakar), Z = yukarı.
//
// Parçalar:
//   "base"   -> yuvarlak taban + kulaklık çukuru + kolon yuvası + kelepçe   [yatay basılır]
//   "column" -> sürgülü iç boru + telefon yuvası başlığı (menteşe kulakları) [dik basılır]
//   "cradle" -> telefon yuvası                                              [olduğu gibi basılır]
//   "assembly" -> montajlı önizleme
//
// Yükseklik: iç boru dış kolona kayar, kelepçe cıvatası (M4) ile sabitlenir.
// Açı: yuva başlıktaki menteşeye bağlı, M4 cıvata + somun ile sürtünme ayarı.
// Kablo: tabanın ortasından girer, borunun içinden çıkar, yuvanın alt rafındaki
//        yuva deliğinden USB-C portuna bağlanır.
//
// Kullanım: openscad -D 'part="cradle"' -o cradle.stl xiaomi17tpro_masaustu_tutucu.scad

part        = "assembly";  // "base", "column", "cradle", "assembly"
tilt        = 15;          // telefonun geriye yatış açısı (derece)
column_top  = 110;         // iç borunun üst yüksekliği (yükseklik ayarı)

$fn = 48;

// ---------- Telefon: Xiaomi 17T Pro 162.2 x 77.5 x 8.25 mm ----------
phone_w = 77.5;
phone_t = 8.25;
fit     = 1.0;             // oynama payı (kılıflıysa 2-3 yap)
W = phone_w + fit;
T = phone_t + fit;

// ---------- Yuva ----------
wall    = 3;
plate_t = 3;
plate_h = 110;
shelf_t = 4;
lip     = 3;
rail_h  = 25;

// ---------- Menteşe (başlıkta) ----------
kn_y    = -9;              // yuva yerel koordinatı
kn_z    = 6;
hinge_r = 6;
hinge_l = 20;
bolt_d  = 4.4;
ear_gap = 1;
ear_t   = 6;
pivot_y = 0;
pivot_z = column_top + 12;

// ---------- Taban ----------
base_w   = 120;
base_d   = 100;
base_r   = 20;
base_t   = 18;
pocket_x  = 72;            // kulaklık çukuru
pocket_y0 = 12;
pocket_y1 = 46;
pocket_d  = 9;
pocket_r  = 6;

// ---------- Kolon ----------
sleeve_od  = 30;
sleeve_id  = 22;
sleeve_top = 50;
tube_od    = 20;
tube_id    = 14;
tube_bottom = 30;
cable_d    = 12;

// =============== YARDIMCI ===============
module rrect(w, d, r, h) {
    hull()
        for (x = [-w/2+r, w/2-r], y = [-d/2+r, d/2-r])
            translate([x, y, 0]) cylinder(r=r, h=h);
}

// =============== YUVA (yerel koordinat, telefon dik) ===============
module cradle() {
    difference() {
        union() {
            translate([-(W/2+wall), -plate_t, 0])
                cube([W+2*wall, plate_t, plate_h]);
            translate([-(W/2+wall), -plate_t, 0])
                cube([W+2*wall, T+lip+plate_t, shelf_t]);
            for (s = [-1, 1]) {
                x0 = s > 0 ? W/2 : -(W/2+wall);
                translate([x0, -plate_t, 0])
                    cube([wall, T+lip+plate_t, rail_h+5]);
                translate([x0, -plate_t, plate_h-rail_h])
                    cube([wall, T+lip+plate_t, rail_h]);
            }
            // menteşe bloğu + silindir
            translate([-hinge_l/2, kn_y, 0])
                cube([hinge_l, -plate_t-kn_y+0.5, kn_z]);
            translate([-hinge_l/2, kn_y, kn_z])
                rotate([0, 90, 0]) cylinder(r=hinge_r, h=hinge_l);
        }
        // şarj kablosu girişi (USB-C portunun altı)
        translate([-6, T/2-3, -1]) cube([12, 6, shelf_t+2]);
        // menteşe deliği
        translate([-hinge_l/2-1, kn_y, kn_z])
            rotate([0, 90, 0]) cylinder(d=bolt_d, h=hinge_l+2);
    }
}

// =============== TABAN ===============
module base() {
    difference() {
        union() {
            rrect(base_w, base_d, base_r, base_t);
            // kolon yuvası
            cylinder(d=sleeve_od, h=sleeve_top);
            // kelepçe kulakları (slit'in iki yanında)
            for (s = [-1, 1])
                translate([12, s > 0 ? 0 : -8, base_t-1])
                    cube([12, 8, sleeve_top-base_t+1]);
        }
        // kolon yuvası iç boşluğu
        translate([0, 0, base_t]) cylinder(d=sleeve_id, h=sleeve_top);
        // kablo deliği (tabanın ortası)
        translate([0, 0, -1]) cylinder(d=cable_d, h=base_t+2);
        // kulaklık çukuru (ön taraf)
        hull()
            for (x = [-pocket_x/2+pocket_r, pocket_x/2-pocket_r],
                 y = [pocket_y0+pocket_r, pocket_y1-pocket_r])
                translate([x, y, base_t-pocket_d])
                    cylinder(r=pocket_r, h=pocket_d+1);
        // kelepçe slit'i (kolonun +X tarafında)
        translate([10, -0.5, base_t]) cube([20, 1, sleeve_top]);
        // kelepçe cıvatası (Y ekseninde)
        translate([18, 0, 36]) rotate([90, 0, 0])
            cylinder(d=bolt_d, h=30, center=true);
        // somun ve cıvata başı yuvaları
        translate([18, -8, 36]) rotate([-90, 0, 0]) cylinder(r=4.3, h=3.4, $fn=6);
        translate([18,  8, 36]) rotate([ 90, 0, 0]) cylinder(r=4.3, h=3.4, $fn=6);
    }
}

// =============== KOLON + BAŞLIK ===============
module column() {
    difference() {
        union() {
            // sürgülü iç boru
            translate([0, 0, tube_bottom])
                cylinder(d=tube_od, h=column_top-tube_bottom);
            // başlık köprüsü
            translate([-11, -7, column_top]) cube([22, 8, 4]);
            // menteşe kulakları
            for (s = [-1, 1])
                translate([s > 0 ? 11 : -17, -7, column_top])
                    cube([6, 8, pivot_z+8-column_top]);
        }
        // kablo kanalı (boru içi)
        translate([0, 0, tube_bottom-1]) cylinder(d=tube_id, h=column_top-tube_bottom+10);
        // menteşe cıvatası
        translate([0, pivot_y, pivot_z]) rotate([0, 90, 0])
            cylinder(d=bolt_d, h=60, center=true);
        // somun yuvaları (dış yüzler)
        for (s = [-1, 1])
            translate([s*15.3, pivot_y, pivot_z]) rotate([0, 90, 0])
                cylinder(r=4.3, h=5, $fn=6, center=true);
    }
}

// =============== MONTAJ ===============
module assembly() {
    base();
    translate([0, 0, 0]) column();
    translate([0, pivot_y, pivot_z])
        rotate([tilt, 0, 0])
            translate([0, -kn_y, -kn_z])
                cradle();
}

if (part == "base")        base();
else if (part == "column") column();
else if (part == "cradle") cradle();
else if (part == "assembly") assembly();
