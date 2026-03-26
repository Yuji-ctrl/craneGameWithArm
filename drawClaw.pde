void drawClaw(color c, float openAngle) {
  fill(c);

  // 1. 手首（ベース部分）
  // ------------------------------------
  pushMatrix();
  translate(0,-30,0);
  // 少し縦長のボックスを中心として描く
  box(20, 20, 20);

  // 2. 四本の指（Finger）
  // ------------------------------------
  // 90度ずつ回転させながら4回描画する
  for (int i = 0; i < 4; i++) {
    pushMatrix();
    // Y軸回転で4方向に配置 (0, 90, 180, 270度)
    rotateY(radians(i * 90));

    // 中心の箱の「端っこ」へ移動（ヒンジの位置）
    //アームが飛び出るので不要
    //translate(10, 0, 0);

    // ★ここで開閉アニメーション！
    // Z軸で回転させて腕を開く
    rotateZ(radians(openAngle));

    // 指の形状を描画（位置調整）
    translate(5, 20, 0); // 回転軸から指の中心へずらす
    box(10, 43, 5);      // 指の形（細長い箱）

    translate(0, 20, 0); // 指の先へ
    rotateZ(radians(-openAngle * 1.5)); // 逆方向に曲げる
    translate(0, 10, 0);
    box(5, 20, 5);


    popMatrix();
  }
  popMatrix();
}
