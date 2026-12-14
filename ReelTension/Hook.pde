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
    maxSpeed = 20;
    resetHook();
  }

  void resetHook() {
    position.x = rodTip.x;
    position.y = rodTip.y;
    velocity.mult(0);
    acceleration.mult(0);
    hookState = 0;
    tension = 0;
    hasFish = false;
    // stop a held space from charging the next cast
    castPower = 0;
    spaceLocked = holdingSpace;
  }

  void applyForce(PVector force) {
    acceleration.add(force);
  }

  void cast(float power) {
    float speed = map(power, 0, 100, 3, 16);
    velocity = new PVector(speed, -speed * 0.45);
    hookState = 1;
  }

  boolean nearBoat() {
    return dist(position.x, position.y, rodTip.x, 185) < 30;
  }

  void update() {
    if (hookState == 0) {
      position.x = rodTip.x;
      position.y = rodTip.y;
    } else {
      if (hookState == 1) {
        // gravity
        applyForce(new PVector(0, 0.3));
      } else if (hookState == 2) {
        // sink
        applyForce(new PVector(0, 0.05));
        // reel in
        if (holdingSpace) {
          PVector toTip = PVector.sub(rodTip, position);
          toTip.normalize();
          toTip.mult(0.4);
          applyForce(toTip);
        }
      } else if (hookState == 3) {
        // tug of war
        PVector toTip = PVector.sub(rodTip, position);
        toTip.normalize();
        if (holdingSpace) {
          toTip.mult(0.55);
          applyForce(toTip);
          if (fishStruggling()) {
            tension = tension + 1.8;
          } else {
            tension = tension + 0.3;
          }
        } else {
          tension = tension - 0.9;
        }
        tension = constrain(tension, 0, 100);
      }

      velocity.add(acceleration);
      velocity.limit(maxSpeed);
      position.add(velocity);
      acceleration.mult(0);

      // water drag
      if (hookState >= 2) {
        velocity.mult(0.9);
      }

      if (hookState == 1 && position.x > worldWidth - radius) {
        position.x = worldWidth - radius;
        velocity.x = velocity.x * -0.5;
      }

      // hit water
      if (hookState == 1 && position.y >= 180) {
        velocity.mult(0.2);
        hookState = 2;
      }

      if (hookState >= 2) {
        position.x = constrain(position.x, radius, worldWidth - radius);
        position.y = constrain(position.y, 180, height - radius);
      }

      // back at boat
      if (hookState == 2 && holdingSpace && nearBoat()) {
        resetHook();
      }
    }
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
