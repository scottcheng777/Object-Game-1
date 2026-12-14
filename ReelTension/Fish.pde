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

  Fish(float startX, float startY, float r) {
    position = new PVector(startX, startY);
    velocity = new PVector(random(1, 2), 0);
    if (random(1) < 0.5) {
      velocity.x = velocity.x * -1;
    }
    acceleration = new PVector(0, 0);
    radius = r;
    maxSpeed = 2;
    struggleForce = 0.3;
    noiseTime = random(100);
    fishState = 0;
    direction = 1;
  }

  void update(Hook targetHook) {
    if (fishState == 2) {
      // fish pulls away
      if (fishStruggling()) {
        PVector away = PVector.sub(targetHook.position, targetHook.rodTip);
        away.normalize();
        away.mult(struggleForce);
        targetHook.applyForce(away);
      }
      position.x = targetHook.position.x;
      position.y = targetHook.position.y;
    } else {
      float d = dist(position.x, position.y, targetHook.position.x, targetHook.position.y);

      // steer toward a free hook nearby
      if (targetHook.hookState == 2 && !targetHook.hasFish && d < 200) {
        fishState = 1;
        PVector steer = PVector.sub(targetHook.position, position);
        steer.normalize();
        steer.mult(0.1);
        acceleration.add(steer);
      } else {
        fishState = 0;
        noiseTime = noiseTime + 0.01;
        velocity.y = map(noise(noiseTime), 0, 1, -1, 1);
        if (abs(velocity.x) < 0.8) {
          velocity.x = direction * 1.2;
        }
      }

      velocity.add(acceleration);
      velocity.limit(maxSpeed);
      position.add(velocity);
      acceleration.mult(0);

      if (position.x < radius || position.x > worldWidth - radius) {
        velocity.x = velocity.x * -1;
      }
      position.x = constrain(position.x, radius, worldWidth - radius);
      position.y = constrain(position.y, 200, height - radius);

      // circle collision, only one fish can bite
      if (targetHook.hookState == 2 && !targetHook.hasFish && d < radius + targetHook.radius) {
        fishState = 2;
        targetHook.hasFish = true;
        targetHook.hookState = 3;
      }
    }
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
    // bright red and shaking means the fish is struggling
    float shakeY = 0;
    if (fishState == 2 && fishStruggling()) {
      fill(255, 40, 40);
      shakeY = sin(frameCount * 1.2) * 3;
    } else if (fishState == 2) {
      fill(255, 130, 60);
    } else {
      fill(255, 170, 60);
    }
    ellipse(0, shakeY, radius * 2.4, radius * 1.4);
    triangle(-radius, shakeY, -radius * 1.8, shakeY - radius * 0.7, -radius * 1.8, shakeY + radius * 0.7);
    fill(0);
    circle(radius * 0.6, shakeY - radius * 0.2, 4);
    popMatrix();
  }
}
