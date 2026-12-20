package com.taotao {
    import flash.display.Sprite;

    public class Target extends Sprite {
        public static const GRAVITY:Number = 0.3;

        public var radius:Number;
        public var points:int;
        public var isBomb:Boolean;

        private var leftHalf:Sprite;
        private var rightHalf:Sprite;
        private var split:Boolean = false;
        private var vy:Number = 0.5;
        private var spin:Number = 0;
        private var life:int = 0;
        private var colorV:uint;

        public function Target(color:uint, radius:Number, points:int, isBomb:Boolean = false, vy0:Number = 0.5) {
            this.colorV = color;
            this.radius = radius;
            this.points = points;
            this.isBomb = isBomb;
            this.vy = vy0;
            leftHalf = new Sprite();
            rightHalf = new Sprite();
            drawHalf(leftHalf, color, -1);
            drawHalf(rightHalf, color, 1);
            if (isBomb) drawFuse();
            addChild(leftHalf);
            addChild(rightHalf);
        }

        public function get color():uint {
            return colorV;
        }

        private function drawFuse():void {
            var g:* = leftHalf.graphics;
            g.lineStyle(2, 0xFF8800);
            g.moveTo(0, -radius);
            g.lineTo(5, -radius - 9);
        }

        private function drawHalf(s:Sprite, color:uint, dir:int):void {
            var r:Number = radius;
            var g:* = s.graphics;
            g.beginFill(color);
            g.moveTo(0, -r);
            g.lineTo(0, r);
            g.curveTo(dir * r, r, dir * r, 0);
            g.curveTo(dir * r, -r, 0, -r);
            g.endFill();
        }

        public function get isSplit():Boolean {
            return split;
        }

        public function slice(dirX:Number):void {
            if (split) return;
            split = true;
            var push:Number = dirX >= 0 ? 6 : -6;
            leftHalf.x = -push;
            rightHalf.x = push;
            vy = -5;
            spin = 0.12;
        }

        public function update():void {
            vy += GRAVITY;
            if (!split) {
                this.y += vy;
            } else {
                life++;
                leftHalf.y += vy;
                rightHalf.y += vy;
                leftHalf.rotation -= spin * 20;
                rightHalf.rotation += spin * 20;
            }
        }

        public function get expired():Boolean {
            return split && life > 90;
        }

        public function hitTest(px:Number, py:Number):Boolean {
            if (split) return false;
            var dx:Number = px - this.x;
            var dy:Number = py - this.y;
            return dx * dx + dy * dy <= radius * radius;
        }
    }
}
