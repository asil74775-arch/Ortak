// Xiaomi 17T Pro - yükseklik ve açı ayarlı, minimal masaüstü telefon tutucu (parametrik)
// Birim: mm. X = genişlik, Y = derinlik (+Y = ön, ekran kullanıcıya bakar), Z = yukarı.
//
// Parçalar:
//   "base"     -> yuvarlatılmış taban + kulaklık çukuru + kolon yuvası + kelepçe  [yatay basılır]
//   "column"   -> sürgülü iç boru + telefon yuvası başlığı                        [dik basılır]
//   "cradle"   -> telefon yuvası                                                  [olduğu gibi basılır]
//   "assembly" -> montajlı önizleme
//
// Yükseklik: iç boru dış kolona kayar, kelepçe cıvatası (M4) ile sabitlenir.
// Açı: yuva başlıktaki menteşeye bağlı, M4 cıvata + somun ile sürtünme ayarı.
// Kablo: tabanın ortasından girer, iç borunun içinden çıkar, yuvanın alt rafındaki
//        delikten USB-C portuna bağlanır.
//
// Kullanım: openscad -D 'part="cradle"' -o cradle.stl xiaomi17tpro_masaustu_tutucu.scad

part       = "assembly";  // "base", "column", "cradle", "assembly"
tilt       = 15;          // telefonun geriye yatış açısı (derece)
column_top = 110;         // iç borunun üst yüksekliği (yükseklik ayarı)

$fn = 48;

// ---------- Telefon: Xiaomi 17T Pro 162.2 x 77.5 x 8.25 mm ----------
phone_w = 77.5;
phone_t = 8.25;
fit     = 1.0;            // oynama payı (kılıflıysa 2-3 yap)
W = phone_w + fit;
T = phone_t + fit;

// ---------- Yuva ----------
wall    = 3;
plate_t = 3;
plate_h = 110;
shelf_t = 4;
lip     = 3;
rail_h  = 25;
edge_r  = 1.4;            // yuva köşe/kenar yuvarlama

// ---------- Menteşe (başlıkta) ----------
kn_y    = -9;
kn_z    = 6;
hinge_r = 6;
hinge_l = 20;
bolt_d  = 4.4;
pivot_y = 0;
pivot_z = column_top + 12;

// ---------- Taban ----------
base_w    = 120;
base_d    = 100;
base_t    = 18;
base_rc   = 14;           // yatayda köşe yarıçapı
base_er   = 5;            // üst/alt kenar yuvarlama
pocket_x  = 72;           // kulaklık çukuru
pocket_y0 = 12;
pocket_y1 = 46;
pocket_d  = 9;
pocket_r  = 6;

// ---------- Kolon ----------
sleeve_od   = 30;
sleeve_id   = 22;
sleeve_top  = 50;
tube_od     = 20;
tube_id     = 14;
tube_bottom = 30;
cable_d     = 12;
fillet_r    = 3;          // kolon-taban birleşim yuvarlatması

// =============== YARDIMCI ===============
// Her kenarı yuvarlatılmış kutu
module rbox(size, r) {
    hull()
        for (x = [r, size[0]-r], y = [r, size[1]-r], z = [r, size[2]-r])
            translate([x, y, z]) sphere(r, $fn=24);
}

// Yatayda köşe yarıçaplı, üst/alt kenarı yuvarlatılmış levha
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
            // arka plaka
            translate([-(W/2+wall), -plate_t, 0])
                rbox([W+2*wall, plate_t, plate_h], edge_r);
            // alt raf
            translate([-(W/2+wall), -plate_t, 0])
                rbox([W+2*wall, T+lip+plate_t, shelf_t], edge_r);
            // yan tutucular (alt ve üst, ortası tuşlar için açık)
            for (s = [-1, 1]) {
                x0 = s > 0 ? W/2 : -(W/2+wall);
                translate([x0, -plate_t, 0])
                    rbox([wall, T+lip+plate_t, rail_h+5], edge_r);
                translate([x0, -plate_t, plate_h-rail_h])
                    rbox([wall, T+lip+plate_t, rail_h], edge_r);
            }
            // menteşe bloğu + silindir
            translate([-hinge_l/2, kn_y, 0])
                rbox([hinge_l, -plate_t-kn_y+0.5, kn_z], edge_r);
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
            rounded_slab(base_w, base_d, base_t, base_rc, base_er);
            // kolon yuvası
            cylinder(d=sleeve_od, h=sleeve_top);
            // kolon-taban yuvarlatma (fillet)
            translate([0, 0, base_t-0.01])
                rotate_extrude($fn=48)
                    difference() {
                        translate([sleeve_od/2-0.01, 0]) square([fillet_r+0.01, fillet_r]);
                        translate([sleeve_od/2+fillet_r, fillet_r]) circle(fillet_r, $fn=32);
                    }
            // kelepçe kulakları
            for (s = [-1, 1])
                translate([12, s > 0 ? 0 : -8, base_t-1])
                    rbox([12, 8, sleeve_top-base_t+1], 2);
        }
        // kolon iç boşluğu
        translate([0, 0, base_t]) cylinder(d=sleeve_id, h=sleeve_top);
        // kablo deliği
        translate([0, 0, -1]) cylinder(d=cable_d, h=base_t+2);
        // kulaklık çukuru
        hull()
            for (x = [-pocket_x/2+pocket_r, pocket_x/2-pocket_r],
                 y = [pocket_y0+pocket_r, pocket_y1-pocket_r])
                translate([x, y, base_t-pocket_d])
                    cylinder(r=pocket_r, h=pocket_d+1);
        // kelepçe slit'i
        translate([10, -0.5, base_t]) cube([20, 1, sleeve_top]);
        // kelepçe cıvatası
        translate([18, 0, 36]) rotate([90, 0, 0])
            cylinder(d=bolt_d, h=30, center=true);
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
            translate([-11, -7, column_top]) rbox([22, 8, 4], 1.5);
            // menteşe kulakları
            for (s = [-1, 1])
                translate([s > 0 ? 11 : -17, -7, column_top])
                    rbox([6, 8, pivot_z+8-column_top], 2);
        }
        // kablo kanalı
        translate([0, 0, tube_bottom-1]) cylinder(d=tube_id, h=column_top-tube_bottom+10);
        // menteşe cıvatası
        translate([0, pivot_y, pivot_z]) rotate([0, 90, 0])
            cylinder(d=bolt_d, h=60, center=true);
        // somun yuvaları
        for (s = [-1, 1])
            translate([s*15.3, pivot_y, pivot_z]) rotate([0, 90, 0])
                cylinder(r=4.3, h=5, $fn=6, center=true);
    }
}

// =============== MONTAJ ===============
module assembly() {
    base();
    column();
    translate([0, pivot_y, pivot_z])
        rotate([tilt, 0, 0])
            translate([0, -kn_y, -kn_z])
                cradle();
}

if (part == "base")          base();
else if (part == "column")   column();
else if (part == "cradle")   cradle();
else if (part == "assembly") assembly();
