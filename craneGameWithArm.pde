import controlP5.*;
ControlP5 cp5;
Slider sld1, sld2;
Button btn1;

float tgtX=0;
float tgtZ=0;
boolean move=false;
float posY=-100;
int score=0;
int lastTime=0;
int interval=2000;

// アームの開閉角度（アニメーション用）
float armAngle = 45;

void setup() {
  cp5=new ControlP5(this);
  size(600, 600, P3D);
  noStroke(); // 線を消したほうがポリゴンっぽくて綺麗です
  resetTarget();
  StartScene();
}

void resetTarget() {
  tgtX=random(0, 300);
  tgtZ=random(0, 300);
}

void resetArm() {
  // アーム位置のリセット
  sld1.setValue(0);
  sld2.setValue(0);
}

void StartScene() {
  sld1=cp5.addSlider("PositionX").setPosition(20, 60).setSize(200, 20).setRange(0, 300).setValue(0);
  sld2=cp5.addSlider("PositionZ").setPosition(20, 100).setSize(200, 20).setRange(0, 300).setValue(0);
  btn1=cp5.addButton("pick").setPosition(250, 60).setSize(60, 40);
}

void draw() {
  background(255);

  float posX=sld1.getValue();
  float posZ=300-sld2.getValue();

  // ライト設定（立体感を出すため追加）
  ambientLight(100, 100, 100);
  directionalLight(255, 255, 255, -1, 1, -1);

  camera(400, -300, 400, 150, 0, 150, 0, 1, 0);

  // --- ターゲットエリアの描画 ---
  pushMatrix();
  fill(0, 0, 150, 50); // 薄い青
  beginShape(QUADS);
  vertex(315, 0, 315);
  vertex(-15, 0, 315);
  vertex(-15, 0, -15);
  vertex(315, 0, -15);
  endShape();

  translate(tgtX, 0, tgtZ);
  fill(255, 100, 0);
  sphere(10); // 球（ターゲット）
  popMatrix();


  // --- アームの動作ロジック ---
  pushMatrix();
  if (move && (posY < -30)) {
    posY++;
  }

  // アームの位置へ移動
  translate(posX, posY, posZ);

  // ★ここを変更：単なるboxではなく、専用のアーム描画関数を呼ぶ
  // 高さによって開閉角度を変える演出
  // -30（一番下）に近づくほど閉じるように計算
  if (posY > -50) {
    // 下にいるときは閉じる（角度を小さくする）
    float targetAngle = map(posY, -50, -30, 45, 10);
    armAngle = lerp(armAngle, targetAngle, 0.2); // スムーズに変化
  } else {
    // 上にいるときは開く（45度）
    armAngle = lerp(armAngle, 45, 0.2);
  }

  // アームを描画する関数を呼び出し（色は赤）
  drawClaw(color(255, 0, 0), armAngle);

  popMatrix();


  // --- 影の描画 ---
  noStroke();
  fill(0, 50);
  beginShape(QUADS);
  vertex(posX-15, -1, posZ+15);
  vertex(posX+15, -1, posZ+15);
  vertex(posX+15, -1, posZ-15);
  vertex(posX-15, -1, posZ-15);
  endShape();

  if (posY >= -30) {
    boolean isHitX = (posX < tgtX + 30 && posX > tgtX - 30);
    boolean isHitZ = (posZ < tgtZ + 30 && posZ > tgtZ - 30);
    // ビット演算子 & ではなく 論理演算子 && の方が安全です
    if (isHitX && isHitZ) {
      score++;
      resetTarget();
    }
    posY = -100;   // アームを最上部へ戻す
    pick();        // moveフラグをfalseに戻す（下降を止める）
    if (millis()-lastTime>interval) {
          resetArm();
        }
  }

  // --- UI描画 ---
  camera(); // カメラリセット
  hint(DISABLE_DEPTH_TEST); // UIを最前面に
  fill(0);
  textSize(50);
  text("得点＝" + score, 400, 100);
  hint(ENABLE_DEPTH_TEST); // 3D描画のために戻す（重要）

  cp5.draw();
}

void pick() {
  move = !move;
}
