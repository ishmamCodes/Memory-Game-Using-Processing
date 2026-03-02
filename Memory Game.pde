//Mohammad Ishmam Bin Aslam
//ma8857@bard.edu
//1 December, 2023
//Final Project: Memory Game with Saved Score

//Declaring all necessary variables for the game
MemoryBoard mb;
BufferedReader reader;
String line;
int[] playerScores;
String[] names;
String finalVal = "";
String name = "";
enum GameMode {EnterName, InGame, EndOfGame};
GameMode gMode;
int[] allScore = new int[99];
int marker = 0;
boolean flag = true;
boolean flag2 = true;
boolean codeRun = true;
int gamelength;
int low;
int high;
float mean;
float median;
float midrange;
int mode;
float total;

void setup() {
  size(300,300);
  gamelength = 10;
  gMode = GameMode.EnterName;
  mb = new MemoryBoard(gamelength);
}

//Handling starting of the game 
void draw() {
  if (flag2) {
    nameDisplay();
  } else {
      ScoreUpdater();
      autoChoiceMaker();
  }
}

//Welcome Screen
void nameDisplay(){
  background(205);
  fill(0);

  switch (gMode){
  case EnterName:
    textSize(15);
    text("Enter your name: "+ name, 19, 100);
    break;
  case InGame:
    background(255, 0, 0);
    textSize(30);
    color(255, 0, 0);
    text("Welcome "+ name+"!", 30, 120);
    text("Press any key to begin!", 10, 160);
    break;
  }
}

//This function check if the game is over 
//if over, it triggers a series of tasks
void ScoreUpdater(){
  //First checking if the game is over
   if (((mb.gameEnds == true) || (mb.mouseCount == gamelength)) &  (codeRun)) {
      delay(400);
      //Updating Score in array
      allScore[marker] = mb.score;
      ScoreCalculator(); //Calculating Statistics of Current session
      printHeader();
      loadScores();
      addScore(name, mb.score); //Adding current score to database
      printScores();
      PrintWriter output=createWriter("Scores.txt"); //Creating a new file
      //Note: this would destroy all the data in the prexisting file, 
      //however, i already have all the data from the prexisting file stored in "finalVal"
      //therefore, no data is lost!
      output.println(finalVal); //Pasting all the data from "finalVal" in new file
      finalVal="";  //Setting the string to empty for next session
      output.flush();
      endScreen();  //Displaying endscreen
      codeRun = false;
  }
}

//This function is used to make choices automatically
void autoChoiceMaker(){
  if ((mb.moreChoices()) & (mb.gameEnds == false)) {
    mb.makeChoice();
  } else {
    //making the last choice disappear
    if (flag == true) {
      delay(500);
      mb.disappear();
      flag = false;
    }
  }
}

//This function reads the file for scores
void printHeader() {
  reader = createReader("Scores.txt");
  playerScores = null;
  names = null;
  //println("\nScore\tName");
  //println("-----\t----");
}

//Extracting data from file
void loadScores() {
  do {
    try {
      line = reader.readLine();
    } catch (IOException e) {
      e.printStackTrace();
      line = null;
    }

    if(line != null) {
      String[] parts = split(line,",");
      addScore(parts[0],int(parts[1]));
    }
  } while (line != null);
}

//Storing the data extracted from file
void addScore(String name, int value) {
  if(playerScores == null) {
    playerScores = new int[1];
    names = new String[1];
    playerScores[0] = value;
    names[0] = name;
  } else {
    int[] tempScores = new int[playerScores.length + 1];
    String[] tempNames = new String[names.length + 1];
    for(int i = 0; i < playerScores.length; i++) {
      tempScores[i] = playerScores[i];
      tempNames[i] = names[i];
    }
    tempScores[playerScores.length] = value;
    tempNames[names.length] = name;
    playerScores = tempScores;
    names = tempNames;
  }
}

//Storing all the data of all players in a variable 
void printScores() {
  sortScores();
  for(int i = 0; i < playerScores.length-1; i++){
    finalVal+=names[i]+","+str(playerScores[i])+"\n";
    //println(playerScores[i] + "\t\t" + names[i]);
  }
  finalVal+=names[playerScores.length-1]+","+str(playerScores[playerScores.length-1]);
  //println(playerScores[playerScores.length-1] + "\t\t" + names[playerScores.length-1]);
}

//This function is used to sort the data of the player's name according to score
void sortScores() {
  // this implements SelectionSort
  for(int i = 0; i < playerScores.length - 1; i++) {
    for(int j = i + 1; j < playerScores.length; j++) {
      if(playerScores[i] < playerScores[j]) {
        int tempScore   = playerScores[i];
        String tempName = names[i];
        playerScores[i] = playerScores[j];
        names[i] = names[j];
        playerScores[j] = tempScore;
        names[j] = tempName;
      }
    }
  }
}

//This function is used to calculate all the stastics
void ScoreCalculator() {
  //sorting the array using bubble sort
  int n = marker+1;
  for (int i = 0; i < n-1; i++) {
    for (int j = 0; j < n-i-1; j++) {
      if (allScore[j] > allScore[j+1]) {
        int temp = allScore[j];
        allScore[j] = allScore[j+1];
        allScore[j+1] = temp;
      }
    }
  }
  //Assigning highest and lowest score from the sorted array
  high = allScore[marker];
  low = allScore[0];

  //Calculating Mean and collecting refData for mode to identify frequency later
  float sum=0;
  int[] refData = new int[marker+1];
  for (int i=0; i < marker+1; i++){
    sum+=allScore[i];
    refData[i]=allScore[i];
  }
  total = sum;
  mean = sum/(marker+1);

  //Calculating Median
  //if odd the middle term
  //if even the average of both middle terms
  if ((marker+1)%2==0) {
    int second = ((marker+1)/2);
    int first = second-1;
    median=((allScore[first] + allScore[second])/2);
  } else {
    median = allScore[ceil((marker+1)/2)];
  }
}

//This function is used to display credit screen and all the statistics data
void endScreen() {
  background(255, 0, 0);
  fill(255);
  textSize(30);
  text("Game Over!", width/2-80, 40);
  textSize(20);
  text("Player: "+name, 10, 70);
  text("Ranking", 200, 70);
  fill(0);
  text("Current Score: "+mb.score,10, 95);
  text("Highest Score: "+high,10, 115);
  text("Lowest Score: "+low, 10, 135);
  text("Mean: "+mean, 10, 155);
  text("Median: "+median, 10, 175);
  text("Total: "+total, 10, 195);
  fill(255);
  textSize(25);
  text("Press Space to Restart!", 30, 290);
  fill(0);
  textSize(20);
  int count=95;
  int num=1;
  for(int i = 0; i < playerScores.length; i++){
    text(names[i]+" "+str(playerScores[i]), 200, count);
    count+=20;
    num+=1;
    if (num==10) {return;}   //Only displaying the name of first 10 in the leaderboard screen
  }
}

//Handles task when keys are pressed
void keyPressed() {
  if (flag2) {
      switch (gMode) {
      case EnterName:
        if (key==CODED) {
          gMode = GameMode.InGame;
         } else {
            if (((key >= 'a') & (key <= 'z')) || ((key >= 'A') & (key <= 'Z'))){
              name = name + key;
          } else {
              gMode = GameMode.InGame;
          }
         }
         break;
      case InGame:
          flag2 = false;
          background(205);
          break;
      case EndOfGame:
      }
  } else {
  //If spaceBar is pressed new game starts
  if (key == ' ')  {
    background(205);
    mb = new MemoryBoard(gamelength);
    flag = true;
    marker+=1;
    //codeRun is used to ensure statistics calculation only happens once after game is over
    codeRun = true;
    }
   }
}

//This function is used to pick the selected circle
void mousePressed() {
  //User can only select circle when the simulation of choice is over
  if (flag==false) {
  mb.userChoice(mouseX, mouseY);
  }
}


class MemoryBoard {
  float[] x;
  float[] y;
  int score = 0;

  int[] choices;
  int choice;
  int temp = -1;
  boolean gameEnds = false;
  int mouseCount = 0;

  //Constructor taking in gameLength Parameter and board
  MemoryBoard(int gameLength) {
    x = new float[9];
    y = new float[9];

    for(int i = 0; i < 3; i++) {
      for(int j = 0; j < 3; j++){
        x[3*i + j] = (width/6) + i*(width/3);
        y[3*i + j] = (width/6) + j*(width/3);
      }
    }
    choices = new int[gameLength];
    choice = 0;
    showBoard(0,0);
  }

  // This function is used to change the color of the circle when required
  // And also draw them on the board
  // modes: init (0), yellow(1), blue (2), red (3)
  void showBoard(int mode, int position) {
    for(int k = 0; k < 9; k++) {
      if(k == position) {
        switch(mode) {
        case 0:
          fill(0);
          break;
        case 1:
          fill(255,255,0);
          break;
        case 2:
          fill(0,0,255);
          break;
        case 3:
          fill(255,0,0);
          break;
        default:
          fill(0);
        }
      } else {
        fill(0);
      }
      ellipse(x[k],y[k],width/6,width/6);
    }
  }

  //returns true until all choices are made
  boolean moreChoices() {
    return choice < choices.length;
  }

  //Randomly chooses a circle on the board
  void makeChoice() {
    int position = round(random(9)) % 9;
    showBoard(1,position);
    delay(500);
    choices[choice++] = position;
  }

  //Resets the board
  void disappear(){
    showBoard(0, choice);
  }

  //This function is used to print the choices
  //Not used in coding since it's a hack!
  void printChoices() {
    for(int i = 0; i < choices.length; i++) {
      print(choices[i] + "  ");
    }
    println("");
  }

  //This function detects whether the user picked the right circle or not
  void userChoice(int mouseX, int mouseY)   {
    if ((gameEnds == false) & (mouseCount < choice)) {
      int index = whichCircleorNot(mouseX, mouseY);
      if (index != -1) {
        temp = index;
        if (choices[mouseCount] == index)    {
          mouseCount += 1;
          score+=10;
          showBoard(2, index);
        } else {
          mouseCount += 1;
          showBoard(3, index);
          gameEnds = true;
        }
      }
       else {
         if (temp != -1) {
           showBoard(0, temp);
           temp = -1;
          }
       }
    }
  }

  //mathematical calculation of whether the click is inside the circle
  double distanceCalc(double a, double b, double c, double d) {
    double dx = a - c;
    double dy = b - d;
    double diff = Math.sqrt(dx*dx + dy*dy);
    return diff;
  }

  //This function detects whether the click is inside a circle on the board
  int whichCircleorNot(float mouseX, float mouseY) {
  for (int k=0; k<9; k++)  {
       double dist = distanceCalc(mouseX, mouseY, x[k], y[k]);
       if (dist<=(width/6)/2){
         return k;
       }
    }
  return -1;
  }
}
