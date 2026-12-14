// Reel Tension
// state: 0 = play, 1 = win, 2 = lose

int state = 0;
int startTime = 0;
int elapsedTime = 0;
int caughtCount = 0;
int linesLeft = 3;
boolean holdingSpace = false;
boolean spaceLocked = false;
float castPower = 0;
String endMessage = "";
Hook playerHook;
ArrayList<Fish> school;

// camera
float worldWidth = 1600;
float camX = 0;

// restart button
float btnX = 300;
float btnY = 350;
float btnW = 200;
float btnH = 50;

void setup() {
  size(800, 600);
  playerHook = new Hook(170, 130);
  school = new ArrayList<Fish>();
  resetGame();
}

void draw() {
  // timer only runs while playing
  if (state == 0) {
    elapsedTime = millis() - startTime;
  }
  drawSky();

  if (state == 0) {
    // charge cast
    if (holdingSpace && !spaceLocked && playerHook.hookState == 0) {
      castPower = castPower + 1.5;
      castPower = constrain(castPower, 0, 100);
    }
    playerHook.update();

    // loop backward for remove
    for (int i = school.size() - 1; i >= 0; i--) {
      Fish f = school.get(i);
      f.update(playerHook);

      if (f.fishState == 2) {
        if (playerHook.tension >= 100) {
          // line snaps
          linesLeft = linesLeft - 1;
          f.fishState = 0;
          playerHook.resetHook();
        } else if (playerHook.nearBoat()) {
          // caught
          caughtCount = caughtCount + 1;
          school.remove(i);
          school.add(new Fish(random(300, worldWidth - 50), random(300, 560), 15));
          playerHook.resetHook();
        }
      }
    }
    updateCamera();
  }

  // draw world with camera
  pushMatrix();
  translate(-camX, 0);
  drawLake();
  for (int i = 0; i < school.size(); i++) {
    school.get(i).display();
  }
  playerHook.display();
  popMatrix();

  if (state == 0) {
    drawHUD();
    checkEndConditions();
  } else {
    drawEndScreen();
  }
}

void updateCamera() {
  float targetX = 0;
  if (playerHook.hookState != 0) {
    targetX = playerHook.position.x - width / 2;
  }
  // ease the camera toward the hook
  camX = camX + (targetX - camX) * 0.08;
  camX = constrain(camX, 0, worldWidth - width);
}

void drawSky() {
  int elapsed = constrain(elapsedTime, 0, 60000);

  // sunset sky
  float r = map(elapsed, 0, 60000, 135, 255);
  float g = map(elapsed, 0, 60000, 206, 110);
  float b = map(elapsed, 0, 60000, 235, 60);
  background(r, g, b);

  // sun timer
  float sunX = map(elapsed, 0, 60000, 100, 700);
  float sunY = 170 - sin(map(elapsed, 0, 60000, 0, PI)) * 120;
  noStroke();
  fill(255, 220, 80);
  circle(sunX, sunY, 50);
}

void drawLake() {
  noStroke();

  fill(30, 90, 160, 200);
  rect(0, 180, worldWidth, height - 180);

  // seaweed
  fill(40, 140, 80);
  for (int i = 0; i < 8; i++) {
    float x = 100 + i * 200;
    triangle(x - 15, height, x + 15, height, x, height - 70);
  }

  // boat and fisher
  fill(120, 70, 30);
  quad(70, 175, 170, 175, 155, 200, 85, 200);
  fill(40);
  rect(112, 140, 14, 35);
  fill(240, 200, 160);
  circle(119, 132, 16);
  stroke(60, 40, 20);
  strokeWeight(3);
  line(124, 152, playerHook.rodTip.x, playerHook.rodTip.y);
  strokeWeight(1);
  noStroke();
}

void drawHUD() {
  noStroke();

  // fish caught
  for (int i = 0; i < 5; i++) {
    float x = 40 + i * 40;
    float y = 30;
    if (i < caughtCount) {
      fill(255, 170, 60);
    } else {
      fill(120);
    }
    ellipse(x, y, 26, 14);
    triangle(x - 12, y, x - 20, y - 7, x - 20, y + 7);
  }

  // lines left
  for (int i = 0; i < 3; i++) {
    float x = width - 40 - i * 30;
    if (i < linesLeft) {
      fill(255);
    } else {
      fill(80);
    }
    rect(x, 18, 18, 24);
  }

  // charge bar and tension bar
  float barHeight = 200;
  stroke(255);
  noFill();
  rect(20, 250, 20, barHeight);
  rect(760, 250, 20, barHeight);
  noStroke();

  float chargeH = map(castPower, 0, 100, 0, barHeight);
  fill(80, 220, 120);
  rect(20, 250 + barHeight - chargeH, 20, chargeH);

  float tensionH = map(playerHook.tension, 0, 100, 0, barHeight);
  if (playerHook.tension < 40) {
    fill(255);
  } else if (playerHook.tension < 75) {
    fill(255, 220, 0);
  } else {
    fill(255, 0, 0);
  }
  rect(760, 250 + barHeight - tensionH, 20, tensionH);
}

void checkEndConditions() {
  if (caughtCount >= 5) {
    state = 1;
    endMessage = "YOU WIN";
  } else if (linesLeft <= 0 || elapsedTime > 60000) {
    state = 2;
    endMessage = "GAME OVER";
  }
}

void drawEndScreen() {
  noStroke();
  fill(0, 160);
  rect(0, 0, width, height);

  fill(255);
  textAlign(CENTER);
  textSize(40);
  text(endMessage, 400, 260);
  textSize(20);
  text("PRESS R OR CLICK TO RESTART", 400, 330);
  textAlign(LEFT);

  // restart button with play icon
  stroke(255);
  fill(80, 160, 220);
  rect(btnX, btnY, btnW, btnH);
  noStroke();
  fill(255);
  triangle(392, 363, 392, 387, 412, 375);
}

// fish struggles during the top half of a sine wave
boolean fishStruggling() {
  return sin(frameCount * 0.05) > 0;
}

void resetGame() {
  school.clear();
  for (int i = 0; i < 8; i++) {
    school.add(new Fish(random(300, worldWidth - 50), random(250, 560), 15));
  }
  caughtCount = 0;
  linesLeft = 3;
  castPower = 0;
  holdingSpace = false;
  spaceLocked = false;
  endMessage = "";
  camX = 0;
  startTime = millis();
  elapsedTime = 0;
  playerHook.resetHook();
  state = 0;
}

void keyPressed() {
  if (key == ' ') {
    holdingSpace = true;
  }
  if (key == 'r' || key == 'R') {
    if (state != 0) {
      resetGame();
    }
  }
}

void keyReleased() {
  if (key == ' ') {
    holdingSpace = false;
    spaceLocked = false;
    // cast
    if (state == 0 && playerHook.hookState == 0 && castPower > 5) {
      playerHook.cast(castPower);
    }
    castPower = 0;
  }
}

void mousePressed() {
  if (state != 0) {
    // click restart button
    if (mouseX > btnX && mouseX < btnX + btnW && mouseY > btnY && mouseY < btnY + btnH) {
      resetGame();
    }
  }
}
