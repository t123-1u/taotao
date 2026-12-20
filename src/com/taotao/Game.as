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
        private var effects:Array = [];
        private var scoreField:TextField;
        private var livesField:TextField;
        private var overField:TextField;
        private var score:int = 0;
        private var lives:int = 3;
        private var gameOver:Boolean = false;
        private var spawnTimer:int = 0;
        private var lastMouseX:Number = 0;
        private var colors:Array = [0xE74C3C, 0x3498DB, 0x2ECC71, 0xF1C40F, 0x9B59B6];

        public function Game(stage:Stage) {
            stageRef = stage;
            initBackground();
            initHud();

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

        private function initHud():void {
            scoreField = new TextField();
            scoreField.autoSize = TextFieldAutoSize.LEFT;
            scoreField.textColor = 0xFFFFFF;
            scoreField.x = 16;
            scoreField.y = 12;
            addChild(scoreField);

            livesField = new TextField();
            livesField.autoSize = TextFieldAutoSize.LEFT;
            livesField.textColor = 0xE74C3C;
            livesField.x = 16;
            livesField.y = 34;
            addChild(livesField);
            updateHud();
        }

        private function updateHud():void {
            scoreField.text = "得分: " + score + "   (小+3 中+2 大+1 别切炸弹)";
            var hearts:String = "";
            for (var i:int = 0; i < lives; i++) {
                hearts += "♥ ";
            }
            livesField.text = "生命: " + (lives > 0 ? hearts : "无");
        }

        private function spawnTarget():void {
            var t:Target;
            var margin:Number;
            if (Math.random() < 0.15) {
                t = new Target(0x2B2B33, 38, 0, true, 0.8);
            } else {
                var r:Number = 28 + Math.random() * 22;
                var color:uint = colors[int(Math.random() * colors.length)];
                var points:int = r < 36 ? 3 : (r < 44 ? 2 : 1);
                var vy0:Number = 0.5 + (50 - r) * 0.03;
                t = new Target(color, r, points, false, vy0);
            }
            margin = t.radius + 20;
            var maxX:Number = Math.max(margin, stageRef.stageWidth - margin);
            t.x = margin + Math.random() * (maxX - margin);
            t.y = -t.radius;
            addChild(t);
            targets.push(t);
        }

        private function onDown(e:MouseEvent):void {
            if (gameOver) {
                restart();
                return;
            }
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
            if (gameOver) {
                updateEffects();
                return;
            }

            spawnTimer++;
            if (spawnTimer > 45 && targets.length < 4) {
                spawnTarget();
                spawnTimer = 0;
            }

            for (var i:int = targets.length - 1; i >= 0; i--) {
                var t:Target = targets[i];
                t.update();
                if (!t.isSplit && blade.hits(t)) {
                    if (t.isBomb) {
                        spawnBurst(t.x, t.y, 0x888888);
                        removeChild(t);
                        targets.splice(i, 1);
                        Sfx.boom();
                        loseLife();
                        continue;
                    }
                    t.slice(lastMouseX > t.x ? 1 : -1);
                    score += t.points;
                    updateHud();
                    Sfx.slice();
                    spawnBurst(t.x, t.y, t.color);
                }
                var missed:Boolean = !t.isSplit && t.y - t.radius > stageRef.stageHeight;
                if (t.expired || missed) {
                    removeChild(t);
                    targets.splice(i, 1);
                    if (missed) loseLife();
                }
            }

            blade.update();
            updateEffects();
        }

        private function spawnBurst(px:Number, py:Number, color:uint):void {
            var ring:Sprite = new Sprite();
            ring.x = px;
            ring.y = py;
            ring.graphics.lineStyle(3, 0xFFFFFF);
            ring.graphics.drawCircle(0, 0, 12);
            addChild(ring);
            effects.push({node: ring, vx: 0, vy: 0, kind: "ring", life: 0});

            for (var i:int = 0; i < 8; i++) {
                var p:Sprite = new Sprite();
                p.x = px;
                p.y = py;
                p.graphics.beginFill(color);
                p.graphics.drawCircle(0, 0, 2 + Math.random() * 2);
                p.graphics.endFill();
                addChild(p);
                var ang:Number = Math.random() * 6.283185;
                var spd:Number = 2 + Math.random() * 3;
                effects.push({node: p, vx: Math.cos(ang) * spd, vy: Math.sin(ang) * spd - 2, kind: "dot", life: 0});
            }
        }

        private function updateEffects():void {
            for (var i:int = effects.length - 1; i >= 0; i--) {
                var fx:Object = effects[i];
                fx.life++;
                if (fx.kind == "ring") {
                    fx.node.scaleX += 0.18;
                    fx.node.scaleY += 0.18;
                    fx.node.alpha -= 0.09;
                } else {
                    fx.node.x += fx.vx;
                    fx.node.y += fx.vy;
                    fx.vy += 0.25;
                    fx.node.alpha -= 0.04;
                }
                if (fx.life > 30 || fx.node.alpha <= 0) {
                    removeChild(Sprite(fx.node));
                    effects.splice(i, 1);
                }
            }
        }

        private function loseLife():void {
            lives--;
            updateHud();
            Sfx.miss();
            if (lives <= 0) doGameOver();
        }

        private function doGameOver():void {
            gameOver = true;
            blade.end();
            Sfx.over();
            overField = new TextField();
            overField.autoSize = TextFieldAutoSize.LEFT;
            overField.textColor = 0xFFFFFF;
            overField.text = "游戏结束\n\n得分: " + score + "\n\n点击屏幕重新开始";
            overField.x = (stageRef.stageWidth - overField.width) / 2;
            overField.y = (stageRef.stageHeight - overField.height) / 2;
            addChild(overField);
        }

        private function restart():void {
            for (var i:int = targets.length - 1; i >= 0; i--) {
                removeChild(targets[i]);
            }
            targets = [];
            for (var j:int = effects.length - 1; j >= 0; j--) {
                removeChild(Sprite(effects[j].node));
            }
            effects = [];
            removeChild(overField);
            overField = null;
            score = 0;
            lives = 3;
            gameOver = false;
            spawnTimer = 0;
            updateHud();
        }
    }
}
