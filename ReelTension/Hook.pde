// hookState: 0 idle, 1 air, 2 water, 3 hooked

class Hook {
  PVector position;
  PVector velocity;
  PVector acceleration;
  PVector rodTip;
  int hookState;
  float radius;
  float tension;
  boolean hasFish;
  float maxSpeed;

  Hook(float tipX, float tipY) {
    rodTip = new PVector(tipX, tipY);
    position = new PVector(tipX, tipY);
    velocity = new PVector(0, 0);
    acceleration = new PVector(0, 0);
    radius = 6;
    maxSpeed = 15;
    resetHook();
  }

  void resetHook() {
    position.set(rodTip.x, rodTip.y);
    velocity.mult(0);
    acceleration.mult(0);
    hookState = 0;
    tension = 0;
    hasFish = false;
  }

  void cast(float power) {
    // step 2
  }

  void update() {
    // step 2
    // step 4
  }

  void display() {
    // line color
    if (tension < 40) {
      stroke(255);
    } else if (tension < 75) {
      stroke(255, 220, 0);
    } else {
      stroke(255, 0, 0);
    }
    strokeWeight(2);

    if (tension >= 75) {
      // shake line
      float midX = (rodTip.x + position.x) / 2 + sin(frameCount * 0.8) * 5;
      float midY = (rodTip.y + position.y) / 2;
      line(rodTip.x, rodTip.y, midX, midY);
      line(midX, midY, position.x, position.y);
    } else {
      line(rodTip.x, rodTip.y, position.x, position.y);
    }

    strokeWeight(1);
    stroke(60);
    fill(220);
    circle(position.x, position.y, radius * 2);
    noStroke();
  }
}
