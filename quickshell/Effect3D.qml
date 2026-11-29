import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

// 3D-эффект закрытия окна: лист со скриншотом и его трёхмерное превращение.
Node {
    id: fx

    property string effect: "fade"
    property string path: ""
    property real t: 0
    property real ww: 0
    property real wh: 0
    property real cx: 0
    property real cy: 0
    property real hold: 0.22

    readonly property real dur: {
        switch (effect) {
        case "fade": return 1.50;
        case "cube": return 1.60;
        case "doors": return 1.70;
        case "flip": return 1.60;
        case "vortex": return 1.60;
        case "pagecurl": return 1.90;
        case "explode": return 1.90;
        default: return 1.60;
        }
    }
    readonly property real q: {
        const x = Math.max(0, Math.min(1, (t - hold) / (dur - hold - 0.05)));
        return x < 0.5 ? 2 * x * x : 1 - Math.pow(-2 * x + 2, 2) / 2;
    }

    function frac(x) {
        return x - Math.floor(x);
    }
    function seed(i, k) {
        return frac(Math.sin(i * 12.9898 + k * 78.233) * 43758.5453);
    }

    position: Qt.vector3d(cx, cy, 0)
    visible: effect !== "origami" && t < dur + 0.05

    readonly property string src: "file://" + path
    readonly property real pageW: ww / 100
    readonly property real pageH: wh / 100

    // ---------- Fade ----------
    Model {
        visible: fx.effect === "fade"
        source: "#Rectangle"
        scale: Qt.vector3d(fx.pageW, fx.pageH, 1)
        materials: PrincipledMaterial {
            lighting: PrincipledMaterial.NoLighting
            alphaMode: PrincipledMaterial.Blend
            baseColorMap: Texture { source: fx.src }
            baseColor: Qt.rgba(1, 1, 1, 1 - fx.q)
        }
    }

    // ---------- Cube ----------
    Node {
        visible: fx.effect === "cube"
        eulerRotation: Qt.vector3d(0, -90 * fx.q, 0)

        Model {
            source: "#Rectangle"
            scale: Qt.vector3d(fx.pageW, fx.pageH, 1)
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                baseColorMap: Texture { source: fx.src }
            }
        }

        // боковая грань куба
        Model {
            source: "#Rectangle"
            position: Qt.vector3d(fx.ww / 2, 0, -fx.ww * 0.3)
            scale: Qt.vector3d(fx.ww * 0.6 / 100, fx.pageH, 1)
            eulerRotation: Qt.vector3d(0, 90, 0)
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                cullMode: Material.NoCulling
                baseColor: "#101014"
            }
        }
    }

    // ---------- Doors ----------
    Node {
        visible: fx.effect === "doors"

        Node {
            position: Qt.vector3d(-fx.ww / 2, 0, 0)
            eulerRotation: Qt.vector3d(0, 100 * fx.q, 0)

            Model {
                position: Qt.vector3d(fx.ww / 4, 0, 0)
                source: "#Rectangle"
                scale: Qt.vector3d(fx.pageW / 2, fx.pageH, 1)
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    baseColorMap: Texture { source: fx.src; scaleU: 0.5; positionU: 0 }
                }
            }
            Model {
                position: Qt.vector3d(fx.ww / 4, 0, -0.7)
                source: "#Rectangle"
                scale: Qt.vector3d(fx.pageW / 2, fx.pageH, 1)
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    cullMode: Material.NoCulling
                    baseColor: "#0E0E12"
                }
            }
        }

        Node {
            position: Qt.vector3d(fx.ww / 2, 0, 0)
            eulerRotation: Qt.vector3d(0, -100 * fx.q, 0)

            Model {
                position: Qt.vector3d(-fx.ww / 4, 0, 0)
                source: "#Rectangle"
                scale: Qt.vector3d(fx.pageW / 2, fx.pageH, 1)
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    baseColorMap: Texture { source: fx.src; scaleU: 0.5; positionU: 0.5 }
                }
            }
            Model {
                position: Qt.vector3d(-fx.ww / 4, 0, -0.7)
                source: "#Rectangle"
                scale: Qt.vector3d(fx.pageW / 2, fx.pageH, 1)
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    cullMode: Material.NoCulling
                    baseColor: "#0E0E12"
                }
            }
        }
    }

    // ---------- Flip ----------
    Node {
        visible: fx.effect === "flip"
        eulerRotation: Qt.vector3d(-92 * fx.q, 0, 0)

        Model {
            source: "#Rectangle"
            scale: Qt.vector3d(fx.pageW, fx.pageH, 1)
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                baseColorMap: Texture { source: fx.src }
            }
        }
        Model {
            position: Qt.vector3d(0, 0, -0.7)
            source: "#Rectangle"
            scale: Qt.vector3d(fx.pageW, fx.pageH, 1)
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                cullMode: Material.NoCulling
                baseColor: "#0E0E12"
            }
        }
    }

    // ---------- Vortex ----------
    Node {
        visible: fx.effect === "vortex"
        position: Qt.vector3d(0, 0, -320 * fx.q)
        eulerRotation: Qt.vector3d(0, 0, 540 * fx.q)
        scale: {
            const s = Math.max(0.02, 1 - 0.98 * fx.q);
            return Qt.vector3d(s, s, s);
        }

        Model {
            source: "#Rectangle"
            scale: Qt.vector3d(fx.pageW, fx.pageH, 1)
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                alphaMode: PrincipledMaterial.Blend
                baseColorMap: Texture { source: fx.src }
                baseColor: Qt.rgba(1, 1, 1, 1 - fx.q)
            }
        }
    }

    // ---------- Page Curl ----------
    Node {
        id: curl

        visible: fx.effect === "pagecurl"

        readonly property real fade: fx.q < 0.55 ? 1 : Math.max(0, 1 - (fx.q - 0.55) / 0.45)

        // неподвижная половина
        Model {
            geometry: ProceduralMesh {
                positions: [
                    Qt.vector3d(-fx.ww / 2, -fx.wh / 2, 0),
                    Qt.vector3d(fx.ww / 2, fx.wh / 2, 0),
                    Qt.vector3d(-fx.ww / 2, fx.wh / 2, 0)
                ]
                uv0s: [Qt.vector2d(0, 0), Qt.vector2d(1, 1), Qt.vector2d(0, 1)]
                normals: [Qt.vector3d(0, 0, 1), Qt.vector3d(0, 0, 1), Qt.vector3d(0, 0, 1)]
                indexes: [0, 1, 2]
            }
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                alphaMode: PrincipledMaterial.Blend
                baseColorMap: Texture { source: fx.src }
                baseColor: Qt.rgba(1, 1, 1, curl.fade)
            }
        }

        // загибающийся угол
        Node {
            id: fold

            readonly property var axis: {
                const l = Math.sqrt(fx.ww * fx.ww + fx.wh * fx.wh) || 1;
                return Qt.vector3d(fx.ww / l, fx.wh / l, 0);
            }

            rotation: Quaternion.fromAxisAndAngle(fold.axis.x, fold.axis.y, fold.axis.z, 105 * fx.q)

            Model {
                geometry: ProceduralMesh {
                    positions: [
                        Qt.vector3d(-fx.ww / 2, -fx.wh / 2, 0),
                        Qt.vector3d(fx.ww / 2, -fx.wh / 2, 0),
                        Qt.vector3d(fx.ww / 2, fx.wh / 2, 0)
                    ]
                    uv0s: [Qt.vector2d(0, 0), Qt.vector2d(1, 0), Qt.vector2d(1, 1)]
                    normals: [Qt.vector3d(0, 0, 1), Qt.vector3d(0, 0, 1), Qt.vector3d(0, 0, 1)]
                    indexes: [0, 1, 2]
                }
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    alphaMode: PrincipledMaterial.Blend
                    baseColorMap: Texture { source: fx.src }
                    baseColor: Qt.rgba(1, 1, 1, curl.fade)
                }
            }

            Model {
                geometry: ProceduralMesh {
                    positions: [
                        Qt.vector3d(-fx.ww / 2, -fx.wh / 2, -0.7),
                        Qt.vector3d(fx.ww / 2, -fx.wh / 2, -0.7),
                        Qt.vector3d(fx.ww / 2, fx.wh / 2, -0.7)
                    ]
                    uv0s: [Qt.vector2d(0, 0), Qt.vector2d(1, 0), Qt.vector2d(1, 1)]
                    normals: [Qt.vector3d(0, 0, -1), Qt.vector3d(0, 0, -1), Qt.vector3d(0, 0, -1)]
                    indexes: [0, 2, 1]
                }
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    alphaMode: PrincipledMaterial.Blend
                    baseColor: Qt.rgba(0.06, 0.06, 0.08, curl.fade)
                }
            }
        }
    }

    // ---------- Explode ----------
    Node {
        visible: fx.effect === "explode"

        Repeater3D {
            model: 24

            Model {
                required property int index

                readonly property int cols: 6
                readonly property int rows: 4
                readonly property int col: index % cols
                readonly property int row: Math.floor(index / cols)
                readonly property real tw: fx.ww / cols
                readonly property real th: fx.wh / rows
                readonly property real sx: -fx.ww / 2 + (col + 0.5) * tw
                readonly property real sy: -fx.wh / 2 + (rows - row - 0.5) * th
                readonly property real r1: fx.seed(index, 1)
                readonly property real r2: fx.seed(index, 2)
                readonly property real r3: fx.seed(index, 3)
                readonly property real r4: fx.seed(index, 4)
                readonly property real e: Math.pow(fx.q, 0.8)
                readonly property real dist: Math.max(fx.ww, fx.wh) * (0.35 + 0.75 * r1) * e

                source: "#Rectangle"
                position: Qt.vector3d(sx + (sx >= 0 ? 1 : -1) * (0.3 + 0.7 * r2) * dist,
                                      sy + (sy >= 0 ? 1 : -1) * (0.2 + 0.8 * r3) * dist - 0.35 * fx.wh * e * e,
                                      (r4 - 0.5) * fx.ww * 0.8 * e)
                eulerRotation: Qt.vector3d(fx.q * 360 * (r2 - 0.5) * 2,
                                           fx.q * 360 * (r3 - 0.5) * 2,
                                           fx.q * 360 * (r1 - 0.5) * 2)
                scale: Qt.vector3d(tw / 100, th / 100, 1)

                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    alphaMode: PrincipledMaterial.Blend
                    baseColorMap: Texture {
                        source: fx.src
                        scaleU: 1 / cols
                        scaleV: 1 / rows
                        positionU: col / cols
                        positionV: (rows - row - 1) / rows
                    }
                    baseColor: Qt.rgba(1, 1, 1, 1 - Math.max(0, (fx.q - 0.55) / 0.45))
                }
            }
        }
    }
}
