package com.taotao {
    import flash.media.Sound;
    import flash.events.SampleDataEvent;

    public class Sfx {
        private static const RATE:Number = 44100;

        public static function slice():void {
            tone("noise", 0, 0, 90, 0.30);
            tone("sine", 900, 1400, 130, 0.18);
        }

        public static function miss():void {
            tone("sine", 220, 90, 300, 0.30);
        }

        public static function boom():void {
            tone("noise", 0, 0, 250, 0.35);
            tone("sine", 120, 40, 350, 0.30);
        }

        public static function over():void {
            tone("sine", 330, 82, 800, 0.30);
        }

        private static function tone(kind:String, f0:Number, f1:Number, ms:int, vol:Number):void {
            var s:Sound = new Sound();
            var pos:int = 0;
            var total:int = int(ms * RATE / 1000);
            s.addEventListener(SampleDataEvent.SAMPLE_DATA, function(e:SampleDataEvent):void {
                for (var i:int = 0; i < 2048; i++) {
                    if (pos >= total) {
                        e.data.writeFloat(0);
                        e.data.writeFloat(0);
                        continue;
                    }
                    var p:Number = pos / total;
                    var f:Number = f0 + (f1 - f0) * p;
                    var env:Number = vol * (1 - p);
                    var v:Number;
                    if (kind == "noise") {
                        v = (Math.random() * 2 - 1) * env;
                    } else {
                        v = Math.sin(pos * f / RATE * 6.283185) * env;
                    }
                    e.data.writeFloat(v);
                    e.data.writeFloat(v);
                    pos++;
                }
            });
            s.play();
        }
    }
}
