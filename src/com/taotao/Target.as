package com.taotao {
    import flash.display.Sprite;

    public class Target extends Sprite {
        public static const RADIUS:Number = 45;

        private var leftHalf:Sprite;
        private var rightHalf:Sprite;
        private var split:Boolean = false;
        private var vy:Number = 0;
        private var spin:Number = 0;
        private var life:int = 0;

        public function Target(color:uint) {
            leftHalf = new Sprite();
            rightHalf = new Sprite();
            drawHalf(leftHalf, color, -1);
            drawHalf(rightHalf, color, 1);
            addChild(leftHalf);
            addChild(rightHalf);
        }

        private function drawHalf(s:Sprite, color:uint, dir:int):void {
            var r:Number = RADIUS;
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
            if (!split) return;
            life++;
            vy += 0.5;
            leftHalf.y += vy;
            rightHalf.y += vy;
            leftHalf.rotation -= spin * 20;
            rightHalf.rotation += spin * 20;
        }

        public function get expired():Boolean {
            return split && life > 90;
        }

        public function hitTest(px:Number, py:Number):Boolean {
            if (split) return false;
            var dx:Number = px - this.x;
            var dy:Number = py - this.y;
            return dx * dx + dy * dy <= RADIUS * RADIUS;
        }
    }
}
