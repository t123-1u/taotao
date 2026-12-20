package com.taotao {
    import flash.display.Sprite;
    import flash.display.Stage;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.text.TextField;
    import flash.text.TextFieldAutoSize;

    public class Game extends Sprite {
        private var stageRef:Stage;
        private var blade:Blade;
        private var targets:Array = [];
        private var scoreField:TextField;
        private var score:int = 0;
        private var spawnTimer:int = 0;
        private var lastMouseX:Number = 0;
        private var colors:Array = [0xE74C3C, 0x3498DB, 0x2ECC71, 0xF1C40F, 0x9B59B6];

        public function Game(stage:Stage) {
            stageRef = stage;
            initBackground();
            initScore();

            blade = new Blade();
            addChild(blade);

            stage.addEventListener(MouseEvent.MOUSE_DOWN, onDown);
            stage.addEventListener(MouseEvent.MOUSE_MOVE, onMove);
            stage.addEventListener(MouseEvent.MOUSE_UP, onUp);
            addEventListener(Event.ENTER_FRAME, onFrame);
        }

        private function initBackground():void {
            var bg:Sprite = new Sprite();
            bg.graphics.beginFill(0x1C1C28);
            bg.graphics.drawRect(0, 0, stageRef.stageWidth, stageRef.stageHeight);
            bg.graphics.endFill();
            addChild(bg);
            stageRef.addEventListener(Event.RESIZE, onResize);
        }

        private function onResize(e:Event):void {
            var bg:Sprite = Sprite(getChildAt(0));
            bg.graphics.clear();
            bg.graphics.beginFill(0x1C1C28);
            bg.graphics.drawRect(0, 0, stageRef.stageWidth, stageRef.stageHeight);
            bg.graphics.endFill();
        }

        private function initScore():void {
            scoreField = new TextField();
            scoreField.autoSize = TextFieldAutoSize.LEFT;
            scoreField.textColor = 0xFFFFFF;
            scoreField.x = 16;
            scoreField.y = 12;
            addChild(scoreField);
            updateScore();
        }

        private function updateScore():void {
            scoreField.text = "切中: " + score + "   (按住鼠标划过圆球)";
        }

        private function spawnTarget():void {
            var color:uint = colors[int(Math.random() * colors.length)];
            var t:Target = new Target(color);
            var margin:Number = Target.RADIUS + 20;
            var maxX:Number = Math.max(margin, stageRef.stageWidth - margin);
            var maxY:Number = Math.max(margin + 40, stageRef.stageHeight - margin);
            t.x = margin + Math.random() * (maxX - margin);
            t.y = margin + 40 + Math.random() * (maxY - margin - 40);
            addChild(t);
            targets.push(t);
        }

        private function onDown(e:MouseEvent):void {
            lastMouseX = e.stageX;
            blade.start(e.stageX, e.stageY);
        }

        private function onMove(e:MouseEvent):void {
            lastMouseX = e.stageX;
            blade.move(e.stageX, e.stageY);
        }

        private function onUp(e:MouseEvent):void {
            blade.end();
        }

        private function onFrame(e:Event):void {
            spawnTimer++;
            if (spawnTimer > 45 && targets.length < 4) {
                spawnTarget();
                spawnTimer = 0;
            }

            for (var i:int = targets.length - 1; i >= 0; i--) {
                var t:Target = targets[i];
                t.update();
                if (!t.isSplit && blade.hits(t)) {
                    t.slice(lastMouseX > t.x ? 1 : -1);
                    score++;
                    updateScore();
                }
                if (t.expired) {
                    removeChild(t);
                    targets.splice(i, 1);
                }
            }

            blade.update();
        }
    }
}
