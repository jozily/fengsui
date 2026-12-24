// 烽燧燎原 · 惘梦「切换武将牌」动画
// 由 skills/fengsui_heg__wangmeng.lua 通过 doSuperLightBox 调用：
//   loadData({ names = {...}, found = true/false, finalName = "..." })
//
// 逐张从右滑入展示亮出的武将牌，旧卡向左滑出，金色光带扫过；
// 最后一张定格并亮起光环，随后收尾。帧数随亮出张数变化，约 0.5 秒/张。

import QtQuick
import Qt5Compat.GraphicalEffects

import Fk
import Fk.Components.Common
import LunarLtk
import LunarLtk.Components

Item {
  id: root
  anchors.fill: parent
  z: 100

  property var names: []
  property bool found: false
  property string finalName: ""
  property bool dataReady: false
  property int shown: 0
  property bool activeIsA: true
  property string nameA: "anjiang"
  property string nameB: "anjiang"

  readonly property real cardScale: 1.6
  readonly property real cardW: 93
  readonly property real cardH: 130
  readonly property real centerY: root.height / 2 - root.cardH * root.cardScale / 2

  function cardX(offset) {
    return root.width / 2 + offset - root.cardW / 2;
  }

  function finish() {
    if (roomScene.bigAnim.item === root) {
      roomScene.bigAnim.source = "";
    }
  }

  // 暗场
  Rectangle {
    id: dim
    anchors.fill: parent
    color: "#0d0b12"
    opacity: 0.55
  }

  // 顶部标题
  Column {
    anchors.horizontalCenter: parent.horizontalCenter
    y: Math.max(28, root.height * 0.14)
    spacing: 6
    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "惘  梦"
      color: "#f5dfb0"
      font.pixelSize: 30
      font.bold: true
    }
    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.found ? "逐张亮出 · 命中" : "逐张亮出 · 未命中"
      color: "#c9bc9c"
      font.pixelSize: 15
    }
  }

  // 最后一张定格时的光环
  Rectangle {
    id: halo
    width: root.cardW * root.cardScale + 46
    height: root.cardH * root.cardScale + 46
    x: root.cardX(0) - 23
    y: root.centerY - 23
    radius: 14
    color: "transparent"
    border.width: 3
    border.color: root.found ? "#f3c86b" : "#8a8296"
    opacity: 0
    z: 1
  }

  // 两张交替使用，避免同一张卡在滑动途中切换内容
  GeneralCardItem {
    id: cardA
    scale: root.cardScale
    opacity: 0
    z: 2
    x: root.cardX(0)
    y: root.centerY
    dataModel: Ltk.createGeneralCardModel(root.nameA, { detailed: false })
  }
  GeneralCardItem {
    id: cardB
    scale: root.cardScale
    opacity: 0
    z: 2
    x: root.cardX(0)
    y: root.centerY
    dataModel: Ltk.createGeneralCardModel(root.nameB, { detailed: false })
  }

  // 扫过的金色光带
  Rectangle {
    id: sweep
    width: 22
    height: root.cardH * root.cardScale + 30
    x: -40
    y: root.centerY - 15
    rotation: 16
    opacity: 0
    z: 4
    gradient: Gradient {
      GradientStop { position: 0; color: "#00000000" }
      GradientStop { position: 0.5; color: "#ffe3a3" }
      GradientStop { position: 1; color: "#00000000" }
    }
  }

  PropertyAnimation {
    id: inAnim
    property: "x"
    to: root.cardX(0)
    duration: 260
    easing.type: Easing.OutBack
  }
  PropertyAnimation {
    id: inOpacity
    property: "opacity"
    to: 1
    duration: 200
    easing.type: Easing.OutQuad
  }
  PropertyAnimation {
    id: outAnim
    property: "x"
    to: -root.cardW * root.cardScale - 80
    duration: 260
    easing.type: Easing.InCubic
  }
  PropertyAnimation {
    id: outOpacity
    property: "opacity"
    to: 0
    duration: 220
    easing.type: Easing.InQuad
  }

  SequentialAnimation {
    id: sweepAnim
    running: false
    ParallelAnimation {
      NumberAnimation { target: sweep; property: "x"
                        from: root.width * 0.25; to: root.width * 0.78
                        duration: 320; easing.type: Easing.InOutQuad }
      NumberAnimation { target: sweep; property: "opacity"; to: 0.75; duration: 90 }
    }
    NumberAnimation { target: sweep; property: "opacity"; to: 0; duration: 180 }
  }

  SequentialAnimation {
    id: finaleAnim
    running: false
    ParallelAnimation {
      NumberAnimation { target: halo; property: "opacity"; to: 0.95; duration: 220 }
      NumberAnimation { target: halo; property: "scale"; from: 1.18; to: 1
                        duration: 300; easing.type: Easing.OutBack }
    }
    PauseAnimation { duration: 520 }
    ParallelAnimation {
      NumberAnimation { target: root; property: "opacity"; to: 0; duration: 220 }
      NumberAnimation { target: dim; property: "opacity"; to: 0; duration: 220 }
    }
    ScriptAction { script: root.finish() }
  }

  Timer {
    id: stepTimer
    interval: 440
    repeat: true
    running: false
    onTriggered: root.showNext()
  }

  // 兜底：320ms 内没收到参数就直接收尾，避免残留画面
  Timer {
    interval: 320
    running: true
    repeat: false
    onTriggered: { if (!root.dataReady) root.finish(); }
  }

  function showNext() {
    if (root.shown >= root.names.length) {
      stepTimer.stop();
      finaleAnim.start();
      return;
    }
    var nm = root.names[root.shown];
    root.shown++;
    var incoming = root.activeIsA ? cardA : cardB;
    var outgoing = root.activeIsA ? cardB : cardA;
    if (root.activeIsA) root.nameA = nm; else root.nameB = nm;

    incoming.x = root.width + 60;
    incoming.opacity = 0;
    incoming.scale = root.cardScale * 1.05;
    incoming.z = 3;
    outgoing.z = 2;

    inAnim.target = incoming;
    inOpacity.target = incoming;
    outAnim.target = outgoing;
    outOpacity.target = outgoing;
    inAnim.restart();
    inOpacity.restart();
    if (root.shown > 1) {
      outAnim.restart();
      outOpacity.restart();
    }
    sweepAnim.restart();
    root.activeIsA = !root.activeIsA;
  }

  function loadData(d) {
    d = d || {};
    root.names = d.names || [];
    root.found = d.found === true;
    root.finalName = d.finalName || "";
    root.shown = 0;
    root.activeIsA = true;
    root.nameA = "anjiang";
    root.nameB = "anjiang";
    root.dataReady = true;
    root.opacity = 1;
    dim.opacity = 0.55;
    halo.opacity = 0;
    halo.scale = 1;
    sweep.opacity = 0;
    cardA.opacity = 0;
    cardB.opacity = 0;
    cardA.x = root.cardX(0);
    cardB.x = root.cardX(0);
    if (root.names.length === 0) { root.finish(); return; }
    stepTimer.start();
  }
}
