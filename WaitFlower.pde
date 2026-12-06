class WaitFlower {
  String date;
  String time;
  String placeType;
  String waitFor;
  String outcome;
  String activity;

  int durationMinutes;
  int moodStart;
  int moodEnd;

  float x;
  float y;
  float flowerRadius = 13;
  float stemLength = 48;
  int leafFallStart = -1;

  WaitFlower(TableRow row) {
    date = row.getString("date");
    time = row.getString("time");
    placeType = row.getString("place_type");
    waitFor = row.getString("wait_for");
    durationMinutes = row.getInt("duration_minutes");
    moodStart = row.getInt("mood_start");
    moodEnd = row.getInt("mood_end");
    outcome = row.getString("outcome");
    activity = row.getString("activity");

    // Date plants a flower along the X-axis
    x = map(dateToKey(date), minDateKey, maxDateKey, 18, gardenWidth - 18);

    // Time plants a flower along the Y-axis
    y = gardenTimeY(timeToMinutes(time));
  }

  void display() {
    updateLeafFall(isHovered());
    pushMatrix();
    translate(x, y);
    scale(flowerScale);

    drawStem();
    drawLeaves();
    drawPetals();
    drawOutcomeFace();

    popMatrix();
  }

  String[] infoLines() {
    return new String[] {
      "Date: " + date,
      "Time: " + time,
      "Place: " + placeType.replace('_', ' '),
      "Waiting for: " + waitFor.replace('_', ' '),
      "Duration: " + durationMinutes + " minutes",
      "Mood start: " + moodStart + " / 5",
      "Mood end: " + moodEnd + " / 5",
      "Outcome: " + outcome,
      "Activity: " + activity.replace('_', ' ')
    };
  }
  boolean isHovered() {
    int gardenIndex = activities.indexOf(activity);
    float localX = ((mouseX - cameraX) / cameraZoom - gardenLeft(gardenIndex) - x) / flowerScale;
    float localY = ((mouseY - cameraY) / cameraZoom + scrollY - gardenTop(gardenIndex) - y) / flowerScale;
    return mouseX >= 0 && mouseX < width && mouseY >= 0 && mouseY < height
      && localX >= -34 && localX <= 34 && localY >= -34 && localY <= stemLength;
  }

  void updateLeafFall(boolean hovered) {
    if (!hovered) {
      leafFallStart = -1;
    } else if (leafFallStart < 0) {
      leafFallStart = millis();
    }
  }

  float leafFallTime(int leafIndex) {
    if (leafFallStart < 0) {
      return 0;
    }
    return constrain((millis() - leafFallStart - leafIndex * 100) / 1000.0, 0, 1.7);
  }
  void drawStem() {
    stroke(activityColour(activity));
    strokeWeight(3);
    line(0, flowerRadius, 0, stemLength);
  }

  void drawLeaves() {
    int leafCount = constrain(moodStart, 0, 5);
    noStroke();
    fill(96, 175, 90);

    for (int i = 0; i < leafCount; i++) {
      float leafY = map(i, 0, 4, flowerRadius + 9, stemLength - 3);
      float side = (i % 2 == 0) ? -1 : 1;

      pushMatrix();
      float fallTime = leafFallTime(i);
      float drift = side * (12 * fallTime + 5 * sin(fallTime * 4));
      float drop = 45 * fallTime * fallTime;
      fill(96, 175, 90, 255 * (1 - constrain(fallTime - 0.7, 0, 1)));

      translate(drift, leafY + drop);
      rotate(side * (PI / 6 + fallTime * 2));
      ellipse(side * 7, 0, 14, 6);
      popMatrix();
    }
  }
  void drawPetals() {
    noStroke();
    fill(placeColour());

    int petalCount = petalsFromDuration();

    for (int i = 0; i < petalCount; i++) {
      float angle = TWO_PI * i / petalCount;

      pushMatrix();
      rotate(angle);
      ellipse(flowerRadius + 9, 0, 23, 11);
      popMatrix();
    }
  }

  void drawOutcomeFace() {
    noStroke();
    fill(outcomeColour());
    ellipse(0, 0, flowerRadius * 2, flowerRadius * 2);

    fill(35);
    ellipse(-4, -3, 2.5, 2.5);
    ellipse(4, -3, 2.5, 2.5);

    noFill();
    stroke(35);
    strokeWeight(1.5);

    if (outcome.equals("succeeded")) {
      // Happy
      arc(0, 3, 9, 7, 0, PI);
    } else if (outcome.equals("missed")) {
      // Unhappy
      arc(0, 7, 9, 7, PI, TWO_PI);
    } else {
      // Neutral 
      line(-4, 5, 4, 5);
    }
  }

  int petalsFromDuration() {
    return max(3, durationMinutes);
  }

  color placeColour() {
    if (placeType.equals("station") || placeType.equals("bus_stop")) {
      return color(85, 150, 240); //blue
    } else if (placeType.equals("cafeteria") || placeType.equals("restaurant") || placeType.equals("cafe") || placeType.equals("takeaway")) {
      return color(242, 140, 110); //orange
    } else if (placeType.equals("library")) {
      return color(160, 120, 205); //purple
    } else if (placeType.equals("school") || placeType.equals("lecture_hall")) {
      return color(245, 190, 80); //yellow
    } else {
      return color(130, 195, 140); //green
    }
  }

  color outcomeColour() {
    if (outcome.equals("succeeded")) {
      return color(255, 220, 75); //yellow
    } else if (outcome.equals("missed")) {
      return color(240, 110, 105); //red
    } else {
      return color(190, 195, 205); //grey
    }
  }
}
