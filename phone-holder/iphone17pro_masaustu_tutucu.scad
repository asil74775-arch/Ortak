// iPhone 17 Pro - ayarlanabilir masaüstü telefon tutucu (parametrik)
// Birim: mm. X = genişlik, Y = derinlik (+Y = ön, ekran kullanıcıya bakar), Z = yukarı.
//
// Parçalar:
//   "base"    -> taban (kulaklık çukuru, kablo kanalı, menteşe kulakları)  [yatay basılır]
//   "cradle"  -> telefon yuvası + menteşe ağzı                              [olduğu gibi basılır]
//   "assembly"-> ikisi montajlı hali (önizleme)
//
// Açı ayarı: M4x30 cıvata + M4 somun. Somunu sıkınca açı sabitlenir, gevşetince eğim değişir.
//
// Kullanım:  openscad -D 'part="cradle"' -o cradle.stl iphone17pro_masaustu_tutucu.scad

part = "assembly";   // "base", "cradle", "assembly"
tilt = 15;           // telefonun geriye yatış açısı (derece)

$fn = 48;

// ---------- Telefon ----------
phone_w = 71.5;      // iPhone 17 Pro genişlik
phone_t = 8.75;      // iPhone 17 Pro kalınlık
fit     = 1.0;       // oynama payı (kılıflı kullanımda 2-3 yap)
W = phone_w + fit;   // iç genişlik
T = phone_t + fit;   // iç kalınlık

// ---------- Yuva ----------
wall    = 3;         // yan duvar kalınlığı
plate_t = 3;         // arka plaka kalınlığı
plate_h = 100;       // arka plaka yüksekliği
shelf_t = 4;         // alt raf kalınlığı
lip     = 3;         // ön kenar tutucu uzunluğu
rail_h  = 25;        // alt/üst yan tutucu yüksekliği (ortası butonlar için açık)

// ---------- Menteşe ----------
kn_y    = -9;        // menteşe ekseni (yuva yerel koordinat)
kn_z    = 6;
hinge_r = 6;
hinge_l = 20;        // orta parça genişliği (X)
bolt_d  = 4.4;       // M4 gevşek geçme
ear_gap = 1;
ear_t   = 6;

// ---------- Taban ----------
base_w      = 110;
base_back   = 55;    // Y- tarafa uzunluk
base_front  = 60;    // Y+ tarafa uzunluk
base_t      = 16;
pivot_y     = -35;
pivot_z     = base_t + 10;

// ---------- Kablo ----------
cable_d = 10;

// ---------- Kulaklık çukuru ----------
pocket_w  = 76;
pocket_y0 = -8;
pocket_y1 = 40;
pocket_d  = 9;
pocket_r  = 8;

// =============== YUVA (yerel koordinat, telefon dik) ===============
module cradle() {
    difference() {
        union() {
            // arka plaka
            translate([-(W/2+wall), -plate_t, 0])
                cube([W+2*wall, plate_t, plate_h]);
            // alt raf (telefonun altını taşır)
            translate([-(W/2+wall), -plate_t, 0])
                cube([W+2*wall, T+lip+plate_t, shelf_t]);
            // yan tutucular: alt ve üst (ortası açık, tuşlara yer)
            for (s = [-1, 1]) {
                x0 = s > 0 ? W/2 : -(W/2+wall);
                translate([x0, -plate_t, 0])
                    cube([wall, T+lip+plate_t, rail_h+5]);
                translate([x0, -plate_t, plate_h-rail_h])
                    cube([wall, T+lip+plate_t, rail_h]);
            }
            // menteşe: plakadan geriye çıkan blok + silindir
            translate([-hinge_l/2, kn_y, 0])
                cube([hinge_l, -plate_t-kn_y+0.5, kn_z]);
            translate([-hinge_l/2, kn_y, kn_z])
                rotate([0, 90, 0]) cylinder(r=hinge_r, h=hinge_l);
        }
        // şarj kablosu girişi: alt rafta, USB-C portunun altında
        translate([-6, T/2-3, -1])
            cube([12, 6, shelf_t+2]);
        // menteşe cıvata deliği
        translate([-hinge_l/2-1, kn_y, kn_z])
            rotate([0, 90, 0]) cylinder(d=bolt_d, h=hinge_l+2);
    }
}

// =============== TABAN ===============
module ear(s) {
    translate([s > 0 ? hinge_l/2+ear_gap : -(hinge_l/2+ear_gap+ear_t), pivot_y-7, base_t-1])
        cube([ear_t, 8, pivot_z+8-(base_t-1)]);
}

module base() {
    difference() {
        union() {
            difference() {
                translate([-base_w/2, -base_back, 0])
                    cube([base_w, base_back+base_front, base_t]);
                // kulaklık çukuru (yuvarlak köşeli)
                hull()
                    for (x = [-pocket_w/2+pocket_r, pocket_w/2-pocket_r],
                         y = [pocket_y0+pocket_r, pocket_y1-pocket_r])
                        translate([x, y, base_t-pocket_d])
                            cylinder(r=pocket_r, h=pocket_d+1);
            }
            // menteşe kulakları
            for (s = [-1, 1]) ear(s);
        }
        // menteşe cıvata deliği
        translate([0, pivot_y, pivot_z])
            rotate([0, 90, 0]) cylinder(d=bolt_d, h=2*(hinge_l/2+ear_gap+ear_t)+4, center=true);
        // somun ve cıvata başı yuvaları (dış yüz)
        for (s = [-1, 1])
            translate([s*(hinge_l/2+ear_gap+ear_t-3.4), pivot_y, pivot_z])
                rotate([0, 90, 0]) cylinder(r=4.3, h=4, $fn=6, center=true);
        // kablo kanalı: yuvadan aşağı, sonra arkaya (arka yüzden çıkar)
        translate([0, -21, 6])
            cylinder(d=cable_d, h=14);
        translate([0, -56, 6])
            rotate([-90, 0, 0]) cylinder(d=cable_d, h=36);
    }
}

// =============== MONTAJ ===============
module assembly() {
    base();
    translate([0, pivot_y, pivot_z])
        rotate([tilt, 0, 0])
            translate([0, -kn_y, -kn_z])
                cradle();
}

if (part == "base")        base();
else if (part == "cradle") cradle();
else if (part == "assembly") assembly();
