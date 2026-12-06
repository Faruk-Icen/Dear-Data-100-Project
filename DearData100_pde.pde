ArrayList<WaitFlower> flowers = new ArrayList<WaitFlower>();
ArrayList<String> activities = new ArrayList<String>();

final int gardenColumns = 3;
final int gardenGap = 12;
final float flowerScale = 0.5f;

int minDateKey = Integer.MAX_VALUE;
int maxDateKey = Integer.MIN_VALUE;
float gardenWidth;
float gardenHeight;
float scrollY = 0;
float contentHeight;
int activeGarden = -1;
float cameraZoom = 1;
float cameraX = 0;
float cameraY = 0;
boolean returningToOverview = false;
boolean infoMode = false;
boolean infoKeyDown = false;

void setup() {
  size(1100, 750);
  smooth();

  Table waits = loadTable("waits.csv", "header");
  for (TableRow row : waits.rows()) {
    int dateKey = dateToKey(row.getString("date"));
    minDateKey = min(minDateKey, dateKey);
    maxDateKey = max(maxDateKey, dateKey);
    String activity = row.getString("activity");
    if (!activities.contains(activity)) {
      activities.add(activity);
    }
  }

  if (minDateKey == maxDateKey) {
    maxDateKey++;
  }

  int gardenRows = max(1, (activities.size() + gardenColumns - 1) / gardenColumns);
  float availableWidth = (width - gardenGap * (gardenColumns + 1)) / (float) gardenColumns;

  gardenWidth = min(266, availableWidth);
  gardenHeight = gardenWidth;
  contentHeight = gardenRows * (gardenHeight + gardenGap) + gardenGap;

  for (TableRow row : waits.rows()) {
    flowers.add(new WaitFlower(row));
  }
}

void draw() {
  background(240);
  updateCamera();
  pushMatrix();
  translate(cameraX, cameraY);
  scale(cameraZoom);
  translate(0, -scrollY);
  for (int i = 0; i < activities.size(); i++) {
    String activity = activities.get(i);
    float left = gardenLeft(i);
    float top = gardenTop(i);

    pushMatrix();
    translate(left, top);
    drawGarden(activity);
    popMatrix();
  }
  popMatrix();
  drawInfoOverlay();
}

void keyPressed() {
  if ((key == 'i' || key == 'I') && !infoKeyDown) {
    infoMode = !infoMode;
    infoKeyDown = true;
  }
}

void keyReleased() {
  if (key == 'i' || key == 'I') {
    infoKeyDown = false;
  }
}

WaitFlower hoveredFlower() {
  WaitFlower closest = null;
  float closestDistance = Float.MAX_VALUE;
  for (WaitFlower flower : flowers) {
    if (flower.isHovered()) {
      int index = activities.indexOf(flower.activity);
      float screenX = cameraX + (gardenLeft(index) + flower.x) * cameraZoom;
      float screenY = cameraY + (gardenTop(index) + flower.y - scrollY) * cameraZoom;
      float distance = dist(mouseX, mouseY, screenX, screenY);
      if (distance < closestDistance) {
        closest = flower;
        closestDistance = distance;
      }
    }
  }
  return closest;
}

void drawInfoOverlay() {
  pushStyle();
  textSize(13);
  textAlign(LEFT, BASELINE);
  noStroke();
  fill(240, 245);
  rect(10, height - 31, 245, 23, 5);
  fill(45);
  text(infoMode ? "Info mode ON  |  I to turn off" : "I to turn on flower info", 18, height - 15);

  if (infoMode) {
    WaitFlower flower = hoveredFlower();
    if (flower != null) {
      drawInfoBubble(flower);
    }
  }
  popStyle();
}

void drawInfoBubble(WaitFlower flower) {
  String[] lines = flower.infoLines();
  textSize(15);
  float bubbleWidth = 240;
  for (String line : lines) {
    bubbleWidth = max(bubbleWidth, textWidth(line) + 32);
  }
  float bubbleHeight = lines.length * 23 + 24;
  float bubbleX = constrain(mouseX + 20, 10, width - bubbleWidth - 10);
  boolean above = mouseY >= bubbleHeight + 28;
  float bubbleY = above ? mouseY - bubbleHeight - 18 : mouseY + 18;
  bubbleY = constrain(bubbleY, 10, height - bubbleHeight - 10);
  float tailX = constrain(mouseX, bubbleX + 16, bubbleX + bubbleWidth - 16);
  float tailY = above ? bubbleY + bubbleHeight : bubbleY;

  noStroke();
  fill(0, 30);
  rect(bubbleX + 3, bubbleY + 4, bubbleWidth, bubbleHeight, 12);
  fill(255);
  triangle(tailX - 10, tailY, mouseX, mouseY, tailX + 10, tailY);
  rect(bubbleX, bubbleY, bubbleWidth, bubbleHeight, 12);
  fill(35);
  textAlign(LEFT, BASELINE);
  for (int i = 0; i < lines.length; i++) {
    text(lines[i], bubbleX + 16, bubbleY + 25 + i * 23);
  }
}
void mouseWheel(processing.event.MouseEvent event) {
  activeGarden = -1;
  returningToOverview = true;
  scrollY = constrain(scrollY + event.getCount() * 40, 0, max(0, contentHeight - height));
}

float gardenLeft(int index) {
  float gridWidth = gardenColumns * gardenWidth + (gardenColumns - 1) * gardenGap;
  return (width - gridWidth) / 2 + (index % gardenColumns) * (gardenWidth + gardenGap);
}

float gardenTop(int index) {
  return gardenGap + (index / gardenColumns) * (gardenHeight + gardenGap);
}

boolean isOverGarden(int index, float zoom, float offsetX, float offsetY) {
  float left = offsetX + gardenLeft(index) * zoom;
  float top = offsetY + (gardenTop(index) - scrollY) * zoom;
  return mouseX >= left && mouseX <= left + gardenWidth * zoom
    && mouseY >= top && mouseY <= top + gardenHeight * zoom;
}

void updateCamera() {
  boolean pointerInside = mouseX >= 0 && mouseX < width && mouseY >= 0 && mouseY < height;
  boolean pointerMoved = mouseX != pmouseX || mouseY != pmouseY;

  if (activeGarden >= 0) {
    boolean overGarden = isOverGarden(activeGarden, cameraZoom, cameraX, cameraY);
    boolean overStartingPosition = cameraZoom < 2.19 && isOverGarden(activeGarden, 1, 0, 0);
    if (!pointerInside || (pointerMoved && !overGarden && !overStartingPosition)) {
      activeGarden = -1;
      returningToOverview = true;
    }
  } else if (!returningToOverview && pointerInside) {
    for (int i = 0; i < activities.size(); i++) {
      if (isOverGarden(i, cameraZoom, cameraX, cameraY)) {
        activeGarden = i;
        break;
      }
    }
  }

  float targetZoom = 1;
  float targetX = 0;
  float targetY = 0;
  if (activeGarden >= 0) {
    targetZoom = 2.2;
    targetX = width / 2.0 - (gardenLeft(activeGarden) + gardenWidth / 2) * targetZoom;
    targetY = height / 2.0 - (gardenTop(activeGarden) - scrollY + gardenHeight / 2) * targetZoom;
  }

  cameraZoom = lerp(cameraZoom, targetZoom, 0.15);
  cameraX = lerp(cameraX, targetX, 0.15);
  cameraY = lerp(cameraY, targetY, 0.15);

  if (returningToOverview && abs(cameraZoom - 1) < 0.001
      && abs(cameraX) < 0.1 && abs(cameraY) < 0.1) {
    cameraZoom = 1;
    cameraX = 0;
    cameraY = 0;
    returningToOverview = false;
  }

}

void mouseExited() {
  activeGarden = -1;
  returningToOverview = true;
}
void drawGarden(String activity) {
  noStroke();
  fill(250);
  rect(0, 0, gardenWidth, gardenHeight, 8);

  stroke(205, 217, 205);
  strokeWeight(1);
  for (int hour = 0; hour <= 24; hour += 4) {
    float y = gardenTimeY(min(hour * 60, 1439));
    line(18, y, gardenWidth - 18, y);
  }

  for (WaitFlower flower : flowers) {
    if (flower.activity.equals(activity)) {
      flower.display();
    }
  }
}

float gardenTimeY(int minutes) {
  return map(minutes, 0, 1439, 44, gardenHeight - 30);
}

int dateToKey(String date) {
  String[] parts = split(date, "-");
  return int(parts[0]) * 31 * 12 + int(parts[1]) * 31 + int(parts[2]);
}

int timeToMinutes(String time) {
  String[] parts = split(time, ":");
  return int(parts[0]) * 60 + int(parts[1]);
}

color activityColour(String activity) {
  if (activity.equals("listening_music")) {
    return color(80, 150, 210); //blue
  } else if (activity.equals("reading")) {
    return color(70, 165, 135); //teal
  } else if (activity.equals("talking")) {
    return color(180, 110, 190); //purple
  } else if (activity.equals("chatting")) {
    return color(194, 71, 107); //pink
  } else if (activity.equals("watching_tv")) {
    return color(119, 89, 65); //brown
  } else if (activity.equals("checking_phone") || activity.equals("scrolling")) {
    return color(235, 165, 75); //orange
  } else {
    return color(96, 175, 90); //green
  }
}
