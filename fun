<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Dash Engine++</title>
<style>
body { margin:0; background:#111; overflow:hidden; font-family:Arial; }
canvas { display:block; margin:auto; background:#1a1a1a; }

#ui {
    position:absolute;
    top:10px;
    left:10px;
    color:white;
    font-size:14px;
    z-index:10;
}

button { margin:2px; }
</style>
</head>
<body>

<div id="ui">
<button onclick="toggleEditor()">Editor</button>
<button onclick="changeSkin()">Skin</button>
<button onclick="saveLevel()">Save</button>
<button onclick="loadLevel()">Load</button>
<div>Score: <span id="score">0</span></div>
<div>Mode: <span id="mode">Play</span></div>
</div>

<canvas id="c" width="900" height="400"></canvas>

<script>
const c = document.getElementById("c");
const ctx = c.getContext("2d");

let gravity = 0.8;
let speed = 5;
let score = 0;
let editor = false;

let skinIndex = 0;
const skins = ["#00ffcc", "#ffcc00", "#ff00aa", "#66ff66"];

let player = {
    x: 80,
    y: 300,
    w: 25,
    h: 25,
    vy: 0,
    jump: false,
    gravityDir: 1,
    scale: 1,
    inverted: false,
    invisible: false
};

let levelData = {
    blocks: [],
    portals: []
};

let keys = {};

// ---------------- INPUT ----------------
document.addEventListener("keydown", e => {
    keys[e.code] = true;
    if (e.code === "Space") jump();
});

document.addEventListener("keyup", e => keys[e.code] = false);

c.addEventListener("touchstart", jump);

// ---------------- JUMP ----------------
function jump(){
    if (!player.jump) {
        player.vy = -12 * player.gravityDir;
        player.jump = true;
    }
}

// ---------------- COLLISION ----------------
function hit(a,b){
    return a.x < b.x + b.w &&
           a.x + a.w > b.x &&
           a.y < b.y + b.h &&
           a.y + a.h > b.y;
}

// ---------------- PORTALS ----------------
function applyPortal(p){

    switch(p.type){

        case "gravity":
            player.gravityDir *= -1;
            break;

        case "speed":
            speed = p.value;
            break;

        case "jump":
            player.vy = -18 * player.gravityDir;
            break;

        case "mini":
            player.scale = 0.6;
            break;

        case "big":
            player.scale = 1.4;
            break;

        case "reverse":
            player.inverted = !player.inverted;
            break;

        case "invis":
            player.invisible = !player.invisible;
            break;

        case "teleport":
            player.x = p.toX;
            player.y = p.toY;
            break;
    }
}

function checkPortals(){
    levelData.portals.forEach(p=>{
        if (hit(player,p)){
            applyPortal(p);
        }
    });
}

// ---------------- LEVEL ----------------
function loadDefault(){
    levelData.blocks = [
        {x:200,y:320,w:100,h:20},
        {x:420,y:280,w:100,h:20},
        {x:650,y:250,w:100,h:20}
    ];

    levelData.portals = [
        {x:300,y:300,w:25,h:60,type:"gravity"},
        {x:380,y:300,w:25,h:60,type:"speed",value:9},
        {x:480,y:300,w:25,h:60,type:"jump"},
        {x:560,y:300,w:25,h:60,type:"mini"},
        {x:620,y:300,w:25,h:60,type:"reverse"},
        {x:700,y:300,w:25,h:60,type:"invis"},
        {x:780,y:300,w:25,h:60,type:"teleport",toX:120,toY:200}
    ];
}
loadDefault();

// ---------------- SAVE / LOAD ----------------
function saveLevel(){
    localStorage.setItem("dash", JSON.stringify(levelData));
    alert("Saved!");
}

function loadLevel(){
    let d = localStorage.getItem("dash");
    if (d) levelData = JSON.parse(d);
}

// ---------------- UI ----------------
function toggleEditor(){
    editor = !editor;
    document.getElementById("mode").innerText = editor ? "Editor" : "Play";
}

function changeSkin(){
    skinIndex = (skinIndex + 1) % skins.length;
}

// ---------------- UPDATE ----------------
function update(){

    if (!editor){

        let dir = player.inverted ? -1 : 1;

        player.vy += gravity * player.gravityDir;
        player.y += player.vy;

        if (player.y > 320){
            player.y = 320;
            player.vy = 0;
            player.jump = false;
        }

        if (player.y < 0){
            player.y = 0;
            player.vy = 0;
            player.jump = false;
        }

        let px = player.x;
        player.x += (dir * 0); // movement stays auto-run style

        levelData.blocks.forEach(b=>{
            b.x -= speed;

            if (hit(player,b)){
                reset();
            }
        });

        levelData.portals.forEach(p=>{
            p.x -= speed;
        });

        checkPortals();

        score++;
        document.getElementById("score").innerText = score;

        speed += 0.0004;
    }
}

// ---------------- RESET ----------------
function reset(){
    player.y = 300;
    player.vy = 0;
    player.scale = 1;
    player.invisible = false;
    speed = 5;
    score = 0;
}

// ---------------- DRAW ----------------
function draw(){
    ctx.clearRect(0,0,c.width,c.height);

    // ground
    ctx.fillStyle="#333";
    ctx.fillRect(0,340,900,60);

    // player
    if (!player.invisible){
        ctx.fillStyle = skins[skinIndex];
        ctx.fillRect(
            player.x,
            player.y,
            player.w * player.scale,
            player.h * player.scale
        );
    }

    // blocks
    ctx.fillStyle="#ff4444";
    levelData.blocks.forEach(b=>{
        ctx.fillRect(b.x,b.y,b.w,b.h);
    });

    // portals
    levelData.portals.forEach(p=>{
        switch(p.type){
            case "gravity": ctx.fillStyle="#00ffff"; break;
            case "speed": ctx.fillStyle="#ffff00"; break;
            case "jump": ctx.fillStyle="#ff8800"; break;
            case "mini": ctx.fillStyle="#66ff66"; break;
            case "big": ctx.fillStyle="#aa00ff"; break;
            case "reverse": ctx.fillStyle="#ff0066"; break;
            case "invis": ctx.fillStyle="#ffffff"; break;
            case "teleport": ctx.fillStyle="#00ff00"; break;
        }
        ctx.fillRect(p.x,p.y,p.w,p.h);
    });

    if (editor){
        ctx.fillStyle="white";
        ctx.fillText("EDITOR MODE (click to add blocks)", 300, 50);
    }
}

// ---------------- LOOP ----------------
function loop(){
    update();
    draw();
    requestAnimationFrame(loop);
}
loop();

</script>

</body>
</html>
