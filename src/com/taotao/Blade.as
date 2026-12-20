package com.taotao {
    import flash.display.Sprite;
    import flash.events.MouseEvent;
    import flash.geom.Point;

    public class Blade extends Sprite {
        private var points:Vector.<Point> = new Vector.<Point>();
        private var drawing:Boolean = false;
        private var fade:int = 0;

        public function Blade() {
            graphics.lineStyle(3, 0xFFFFFF, 1);
        }

        public function start(x:Number, y:Number):void {
            drawing = true;
            fade = 0;
            points.length = 0;
            points.push(new Point(x, y));
        }

        public function move(x:Number, y:Number):void {
            if (!drawing) return;
            points.push(new Point(x, y));
            redraw();
        }

        public function end():void {
            drawing = false;
        }

        private function redraw():void {
            graphics.clear();
            graphics.lineStyle(3, 0xFFFFFF, 1);
            if (points.length < 2) return;
            graphics.moveTo(points[0].x, points[0].y);
            for (var i:int = 1; i < points.length; i++) {
                graphics.lineTo(points[i].x, points[i].y);
            }
        }

        public function update():void {
            if (drawing) return;
            if (points.length == 0) return;
            fade++;
            if (fade > 6) {
                points.length = 0;
                graphics.clear();
            }
        }

        public function hits(target:Target):Boolean {
            if (points.length < 2) return false;
            for (var i:int = 1; i < points.length; i++) {
                var a:Point = points[i - 1];
                var b:Point = points[i];
                if (segmentHitsTarget(a.x, a.y, b.x, b.y, target)) return true;
            }
            return false;
        }

        private function segmentHitsTarget(x1:Number, y1:Number, x2:Number, y2:Number, t:Target):Boolean {
            var dx:Number = x2 - x1;
            var dy:Number = y2 - y1;
            var steps:int = Math.ceil(Math.sqrt(dx * dx + dy * dy) / 8);
            if (steps < 1) steps = 1;
            for (var i:int = 0; i <= steps; i++) {
                var f:Number = i / steps;
                if (t.hitTest(x1 + dx * f, y1 + dy * f)) return true;
            }
            return false;
        }
    }
}
