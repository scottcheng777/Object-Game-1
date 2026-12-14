// fishState: 0 swim, 1 attracted, 2 hooked

class Fish {
  PVector position;
  PVector velocity;
  PVector acceleration;
  float radius;
  float maxSpeed;
  float struggleForce;
  float noiseTime;
  int fishState;
  int direction;
  boolean isCaught;

  Fish(float startX, float startY, float r) {
    position = new PVector(startX, startY);
    velocity = new PVector(random(1, 2), 0);
    if (random(1) < 0.5) {
      velocity.x = velocity.x * -1;
    }
    acceleration = new PVector(0, 0);
    radius = r;
    maxSpeed = 2;
    struggleForce = 0.25;
    noiseTime = random(100);
    fishState = 0;
    direction = 1;
    isCaught = false;
  }

  void update(Hook targetHook) {
    // step 3
  }

  void display() {
    if (velocity.x > 0) {
      direction = 1;
    } else if (velocity.x < 0) {
      direction = -1;
    }

    pushMatrix();
    translate(position.x, position.y);
    scale(direction, 1);
    noStroke();
    if (fishState == 2) {
      fill(255, 110, 60);
    } else {
      fill(255, 170, 60);
    }
    ellipse(0, 0, radius * 2.4, radius * 1.4);
    triangle(-radius, 0, -radius * 1.8, -radius * 0.7, -radius * 1.8, radius * 0.7);
    fill(0);
    circle(radius * 0.6, -radius * 0.2, 4);
    popMatrix();
  }
}
