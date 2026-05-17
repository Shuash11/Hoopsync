const pptxgen = require("pptxgenjs");

let pres = new pptxgen();
pres.layout = "LAYOUT_16x9";
pres.title = "Hoops Scoreboard Pro - Data Flow Explained";
pres.author = "Code Analysis";

// Helper: Title slide
function addTitleSlide(title, subtitle) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };
  slide.addText(title, {
    x: 0.5, y: 1.8, w: 9, h: 1.2,
    fontSize: 44, bold: true, color: "FF8C00", align: "center"
  });
  if (subtitle) {
    slide.addText(subtitle, {
      x: 0.5, y: 3.2, w: 9, h: 0.6,
      fontSize: 18, color: "FFFFFF", align: "center"
    });
  }
  return slide;
}

// Helper: Section header
function addSectionSlide(title) {
  let slide = pres.addSlide();
  slide.background = { color: "1A1A1A" };
  slide.addText(title, {
    x: 0.5, y: 2.2, w: 9, h: 1,
    fontSize: 36, bold: true, color: "FF8C00", align: "center"
  });
  return slide;
}

// Helper: Explanation slide (title + bullets)
function addExplanationSlide(title, bullets, highlight) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };

  slide.addText(title, {
    x: 0.5, y: 0.4, w: 9, h: 0.7,
    fontSize: 28, bold: true, color: "FF8C00"
  });

  let bulletItems = bullets.map((b, i) => ({
    text: b,
    options: { bullet: true, breakLine: i < bullets.length - 1, color: highlight ? "FFE66D" : "FFFFFF" }
  }));

  slide.addText(bulletItems, {
    x: 0.6, y: 1.2, w: 8.8, h: 3.8,
    fontSize: 16, color: highlight ? "FFE66D" : "FFFFFF", valign: "top"
  });

  return slide;
}

// Helper: Two column explanation
function addTwoColSlide(title, leftTitle, leftItems, rightTitle, rightItems) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };

  slide.addText(title, {
    x: 0.5, y: 0.3, w: 9, h: 0.6,
    fontSize: 26, bold: true, color: "FF8C00"
  });

  // Left column
  slide.addShape(pres.shapes.RECTANGLE, {
    x: 0.4, y: 1.0, w: 4.4, h: 4.2,
    fill: { color: "1E1E1E" },
    line: { color: "4ECDC4", width: 2 }
  });
  slide.addText(leftTitle, {
    x: 0.5, y: 1.1, w: 4.2, h: 0.4,
    fontSize: 14, bold: true, color: "4ECDC4"
  });
  slide.addText(
    leftItems.map((b, i) => ({ text: b, options: { bullet: true, breakLine: i < leftItems.length - 1 } })),
    { x: 0.5, y: 1.6, w: 4.2, h: 3.4, fontSize: 13, color: "FFFFFF" }
  );

  // Right column
  slide.addShape(pres.shapes.RECTANGLE, {
    x: 5.1, y: 1.0, w: 4.4, h: 4.2,
    fill: { color: "1E1E1E" },
    line: { color: "FFE66D", width: 2 }
  });
  slide.addText(rightTitle, {
    x: 5.2, y: 1.1, w: 4.2, h: 0.4,
    fontSize: 14, bold: true, color: "FFE66D"
  });
  slide.addText(
    rightItems.map((b, i) => ({ text: b, options: { bullet: true, breakLine: i < rightItems.length - 1 } })),
    { x: 5.2, y: 1.6, w: 4.2, h: 3.4, fontSize: 13, color: "FFFFFF" }
  );

  return slide;
}

// Helper: Step-by-step flow
function addFlowSlide(title, steps) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };

  slide.addText(title, {
    x: 0.5, y: 0.3, w: 9, h: 0.5,
    fontSize: 24, bold: true, color: "FF8C00"
  });

  let yPos = 1.0;
  steps.forEach((step, i) => {
    // Step number circle
    slide.addShape(pres.shapes.OVAL, {
      x: 0.5, y: yPos + 0.1, w: 0.5, h: 0.5,
      fill: { color: "FF8C00" }
    });
    slide.addText(step.num, {
      x: 0.5, y: yPos + 0.1, w: 0.5, h: 0.5,
      fontSize: 14, bold: true, color: "0D0D0D", align: "center", valign: "middle"
    });

    // Step content
    slide.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x: 1.1, y: yPos, w: 8.4, h: 0.7,
      fill: { color: "1E1E1E" },
      line: { color: step.highlight ? "FF8C00" : "444444", width: step.highlight ? 2 : 1 },
      rectRadius: 0.05
    });
    slide.addText(step.text, {
      x: 1.3, y: yPos, w: 8.0, h: 0.7,
      fontSize: 13, color: "FFFFFF", valign: "middle"
    });

    yPos += 0.82;
  });

  return slide;
}

// Helper: Code explanation slide
function addCodeExplSlide(title, explanation, code, fileNote) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };

  slide.addText(title, {
    x: 0.5, y: 0.3, w: 9, h: 0.5,
    fontSize: 24, bold: true, color: "FF8C00"
  });

  // Explanation text
  slide.addText(explanation, {
    x: 0.5, y: 0.85, w: 9, h: 0.5,
    fontSize: 13, color: "AAAAAA", italic: true
  });

  // Code box
  slide.addShape(pres.shapes.RECTANGLE, {
    x: 0.5, y: 1.4, w: 9, h: 3.7,
    fill: { color: "1E1E1E" },
    line: { color: "333333", width: 1 }
  });

  slide.addText(code, {
    x: 0.7, y: 1.5, w: 8.6, h: 3.5,
    fontSize: 10, color: "D4D4D4", valign: "top",
    fontFace: "Courier New"
  });

  if (fileNote) {
    slide.addText(fileNote, {
      x: 0.7, y: 5.1, w: 8.6, h: 0.35,
      fontSize: 10, color: "FF8C00", italic: true
    });
  }

  return slide;
}

// ============ SLIDES ============

addTitleSlide("Hoops Scoreboard Pro", "Data Flow Explained - Plain English Version");

// Slide 2: What is this app?
addExplanationSlide("What is this app?", [
  "A basketball scoreboard mobile app",
  "Built with Flutter (like React Native but for mobile)",
  "Tracks live basketball games - scores, fouls, time",
  "Saves match history to a local database (SQLite)",
  "Dark theme with orange accents - looks like a real scoreboard"
]);

// Slide 3: File Structure Overview
{
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };
  slide.addText("How the code is organized", {
    x: 0.5, y: 0.3, w: 9, h: 0.6,
    fontSize: 28, bold: true, color: "FF8C00"
  });
  slide.addText("The lib/ folder has 5 main folders:", {
    x: 0.5, y: 0.95, w: 9, h: 0.4,
    fontSize: 14, color: "AAAAAA"
  });

  let folders = [
    { name: "models/", color: "4ECDC4", desc: "Data containers - like blueprints for objects (Team, Match, etc.)" },
    { name: "screens/", color: "FFE66D", desc: "Full pages - each screen users see (Home, Scoreboard, etc.)" },
    { name: "services/", color: "FF6B6B", desc: "Business logic - Database operations live here" },
    { name: "widgets/", color: "C4FF4E", desc: "Reusable parts - buttons, cards, clock displays" },
    { name: "utils/", color: "9B59B6", desc: "Helpers - theme colors, app-wide constants" },
  ];

  let yPos = 1.4;
  folders.forEach((f) => {
    slide.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x: 0.5, y: yPos, w: 1.5, h: 0.65,
      fill: { color: "1E1E1E" },
      line: { color: f.color, width: 2 },
      rectRadius: 0.05
    });
    slide.addText(f.name, {
      x: 0.5, y: yPos, w: 1.5, h: 0.65,
      fontSize: 12, bold: true, color: f.color, align: "center", valign: "middle", fontFace: "Courier New"
    });
    slide.addText(f.desc, {
      x: 2.1, y: yPos, w: 7.4, h: 0.65,
      fontSize: 13, color: "FFFFFF", valign: "middle"
    });
    yPos += 0.78;
  });
}

// Slide 4: Section - Data Models
addSectionSlide("Data Models - What data do we store?");

// Slide 5: What is a Data Model?
addExplanationSlide("What is a Data Model?", [
  "A data model is like a blueprint or template",
  "It defines WHAT data we need to store",
  "Example: A Team needs: name, score, fouls",
  "Example: A Match needs: two teams, time, period, history",
  "Models also have methods to convert data TO/FROM database format"
], true);

// Slide 6: Team Model
addCodeExplSlide(
  "Team Model - team.dart",
  "A Team has: a name, current score, and foul count. Simple.",
  `class Team {
  String name;    // Team name like "HOME" or "LAKERS"
  int score;      // Current points (0, 1, 2, 3...)
  int fouls;      // Total fouls committed

  // Convert Team to a format SQLite can store
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'score': score,
      'fouls': fouls,
    };
  }

  // Rebuild Team from database data
  factory Team.fromMap(Map data) {
    return Team(
      name: data['name'],
      score: data['score'],
      fouls: data['fouls'],
    );
  }
}`,
  "models/team.dart - The simplest model"
);

// Slide 7: QuarterData Model
addCodeExplSlide(
  "QuarterData Model - quarter_data.dart",
  "Stores score and fouls FOR EACH QUARTER. Q1, Q2, Q3, Q4, and OT (overtime).",
  `class QuarterData {
  int quarter;    // 1, 2, 3, 4, or 5 (for OT)
  int homeScore;  // Home team points this quarter
  int awayScore;  // Away team points this quarter
  int homeFouls;  // Home team fouls this quarter
  int awayFouls;  // Away team fouls this quarter

  String get label {
    return quarter == 5 ? 'OT' : 'Q$quarter';
    // quarter=1 returns "Q1"
    // quarter=5 returns "OT"
  }
}`,
  "models/quarter_data.dart - Per-quarter stats"
);

// Slide 8: BasketballMatch Model
addCodeExplSlide(
  "BasketballMatch Model - match.dart",
  "The MAIN model. Contains everything about a game - teams, time, period, and quarter history.",
  `class BasketballMatch {
  Team homeTeam;           // Home team object
  Team awayTeam;          // Away team object
  int period;             // Current quarter (1-4) or 5 for OT
  Duration gameTime;      // Time remaining in quarter
  int shotClock;          // 24 or 14 seconds
  List<QuarterData> quarterHistory;  // Score per quarter

  // before changing quarter, call this to save current scores
  void snapshotCurrentQuarter() {
    // Saves homeScore, awayScore, fouls to quarterHistory
  }

  // Converts match to SQLite-friendly format
  Map<String, dynamic> toMap() => {
    'homeTeamName': homeTeam.name,
    'homeTeamScore': homeTeam.score,
    // ... more flat fields ...
    'quarterData': jsonEncode(quarterHistory),  // JSON string!
  };
}`,
  "models/match.dart - The core game data"
);

// Slide 9: Section - Database Service
addSectionSlide("Database Service - Where data is stored");

// Slide 10: What is SQLite?
addExplanationSlide("What is SQLite?", [
  "SQLite is a simple database that stores data in ONE file on your phone",
  "The file is called 'hoops_sync.db' and lives in your app's documents folder",
  "It stores data in TABLES (like Excel spreadsheets)",
  "Columns = fields, Rows = individual records",
  "We use sqflite package to interact with it from Flutter"
], true);

// Slide 11: Database Schema
addCodeExplSlide(
  "Database Schema - The 'matches' table",
  "This is how a match is stored in SQLite. All data is 'flattened' - no nested objects.",
  `TABLE: matches (each row = one basketball game)

COLUMNS:
- id              (auto-number, like row number)
- homeTeamName    "HOME"
- awayTeamName    "GUEST"
- homeTeamScore   45
- awayTeamScore   42
- homeTeamFouls   5
- awayTeamFouls   3
- period          3           (currently in Q3)
- gameTimeSeconds 720         (12 minutes = 720 sec)
- shotClock       24
- quarterMinutes  12
- createdAt       "2026-01-15T14:30:00"
- quarterData     "[{quarter:1,...},{quarter:2,...}]"  <- JSON!`,
  "This is what gets saved to the database file"
);

// Slide 12: DatabaseService Singleton
addCodeExplSlide(
  "DatabaseService - The bridge between app and SQLite",
  "Singleton means ONE instance exists for the whole app. Like a hotline to the database.",
  `class DatabaseService {
  // ONE instance forever (singleton pattern)
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  Database? _database;  // The actual SQLite connection

  // Lazy init - opens DB only when first needed
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Where the DB file lives
  Future<Database> _initDatabase() async {
    path = join(await getDatabasesPath(), 'hoops_sync.db');
    return openDatabase(path, version: 3,
      onCreate: _createTables,   // First time: make tables
      onUpgrade: _onUpgrade      // Future: alter tables
    );
  }
}`,
  "services/database_service.dart - Singleton pattern"
);

// Slide 13: CRUD Operations
addCodeExplSlide(
  "CRUD Operations - What we can do with data",
  "CRUD = Create, Read, Update, Delete. These are the 4 basic database operations.",
  `// 1. CREATE - Save a new match
Future<int> saveMatch(BasketballMatch match) {
  db.insert('matches', match.toMap());
  // INSERT INTO matches VALUES (...)
}

// 2. READ - Get ALL matches for history
Future<List<BasketballMatch>> getAllMatches() {
  rows = db.query('matches', orderBy: 'createdAt DESC');
  // SELECT * FROM matches ORDER BY createdAt DESC
  return rows.map(BasketballMatch.fromMap).toList();
}

// 3. UPDATE - Update an existing match
Future<int> updateMatch(BasketballMatch match) {
  db.update('matches', match.toMap(),
    where: 'id = ?', whereArgs: [match.id]);
}

// 4. DELETE - Delete by ID
Future<int> deleteMatch(int id) {
  db.delete('matches', where: 'id = ?', whereArgs: [id]);
}`,
  "services/database_service.dart - All DB operations"
);

// Slide 14: Section - Screen Navigation
addSectionSlide("Screen Navigation - How users flow through the app");

// Slide 15: App Starting Flow
addFlowSlide("App Start: What happens when you open the app?", [
  { num: "1", text: "main.dart runs: runApp(MyApp())", highlight: false },
  { num: "2", text: "MyApp shows HomeScreen (the main dashboard)", highlight: true },
  { num: "3", text: "HomeScreen initState() calls _loadMatches()", highlight: true },
  { num: "4", text: "_loadMatches() calls DatabaseService().getAllMatches()", highlight: true },
  { num: "5", text: "SQLite query returns all past matches", highlight: false },
  { num: "6", text: "setState() updates UI with match list", highlight: false },
]);

// Slide 16: Start New Match Flow
addFlowSlide("Starting a new match: Home → Settings → Scoreboard", [
  { num: "1", text: "User taps 'START NEW MATCH' on HomeScreen", highlight: true },
  { num: "2", text: "Navigator.push → SettingsScreen (team name setup)", highlight: true },
  { num: "3", text: "User enters: Home team name, Away team name, Quarter duration", highlight: false },
  { num: "4", text: "User taps 'CONFIRM & GO TO COURT'", highlight: false },
  { num: "5", text: "NEW BasketballMatch object created with Team objects inside", highlight: true },
  { num: "6", text: "Match object passed to ScoreboardScreen via constructor", highlight: true },
  { num: "7", text: "Live scoreboard shown - timer starts when user hits play", highlight: false },
]);

// Slide 17: During Gameplay
addExplanationSlide("During Gameplay - What data changes?", [
  "When user taps +1: match.homeTeam.score++ (or awayTeam)",
  "When foul: match.homeTeam.fouls++ and clocks pause",
  "Timer ticks: match.gameTime decreases by 1 second",
  "Shot clock: match.shotClock counts down from 24",
  "At quarter end: match.snapshotCurrentQuarter() saves scores to history",
  "match.prepareNextQuarter() gets ready for next period"
], true);

// Slide 18: End Match Flow
addFlowSlide("Ending a match: Scoreboard → PostGame → Home", [
  { num: "1", text: "User taps 'END MATCH' button", highlight: true },
  { num: "2", text: "Navigator.pushReplacement → PostGameScreen", highlight: true },
  { num: "3", text: "PostGameScreen.initState() calls _saveMatch()", highlight: true },
  { num: "4", text: "match.snapshotCurrentQuarter() saves final quarter", highlight: false },
  { num: "5", text: "DatabaseService().saveMatch(match) - INSERT to SQLite", highlight: true },
  { num: "6", text: "User sees final score display with quarter breakdown", highlight: false },
  { num: "7", text: "User taps 'EXIT TO HOME' → Navigator.pushAndRemoveUntil", highlight: false },
  { num: "8", text: "HomeScreen shows again with _loadMatches() - new match appears", highlight: true },
]);

// Slide 19: Delete Match Flow
addExplanationSlide("Deleting a match: HomeScreen", [
  "User sees match in the list on HomeScreen",
  "User taps delete (trash) icon on the match card",
  "_confirmDelete() shows dialog: 'Are you sure?'",
  "If user confirms: DatabaseService().deleteMatch(match.id)",
  "SQLite executes: DELETE FROM matches WHERE id = ?",
  "Call _loadMatches() again to refresh the list"
], false);

// Slide 20: Section - Data Passing
addSectionSlide("How data passes between screens");

// Slide 21: Data Passing Summary
addTwoColSlide(
  "Data passing between screens",
  "Navigator.push()",
  [
    "Goes TO a new screen",
    "Can pass data via constructor",
    "User can tap BACK to return",
    "Example: HomeScreen → SettingsScreen"
  ],
  "Navigator.pushReplacement()",
  [
    "Replaces current screen",
    "User CANNOT go back",
    "Like closing a door behind you",
    "Example: Scoreboard → PostGameScreen"
  ]
);

// Slide 22: Constructor Passing
addCodeExplSlide(
  "Passing data via constructor",
  "When navigating, we create the new screen and pass data in its constructor.",
  `// Example 1: SettingsScreen needs NO data from HomeScreen
// Just Navigator.push() and it creates itself
Navigator.push(context, MaterialPageRoute(
  builder: (c) => const SettingsScreen()
));

// Example 2: ScoreboardScreen NEEDS the match object
final match = BasketballMatch(homeTeam: Team(name: "HOME"), ...);
Navigator.push(context, MaterialPageRoute(
  builder: (c) => ScoreboardScreen(match: match)  // Pass match!
));

// In ScoreboardScreen constructor:
class ScoreboardScreen extends StatefulWidget {
  final BasketballMatch match;  // Received!
  const ScoreboardScreen({super.key, required this.match});
}`,
  "Data flows FROM parent TO child via constructor"
);

// Slide 23: Complete Picture
addExplanationSlide("The Complete Data Flow - Putting it all together", [
  "1. User opens app → HomeScreen loads past matches from SQLite",
  "2. User taps 'START NEW' → SettingsScreen (no data passed)",
  "3. User enters team names → BasketballMatch CREATED",
  "4. Match passed to ScoreboardScreen → LIVE GAMEPLAY",
  "5. During game: match object's fields are updated (score, time, etc.)",
  "6. User ends game → PostGameScreen receives match",
  "7. match.toMap() converts to row format → SQLite INSERT",
  "8. Back to HomeScreen → getAllMatches() shows updated list",
  "9. User can delete: match.id used in DELETE query"
], true);

// Slide 24: End
{
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };
  slide.addText("That's the data flow!", {
    x: 0.5, y: 1.8, w: 9, h: 1,
    fontSize: 40, bold: true, color: "FF8C00", align: "center"
  });
  slide.addText("Questions?", {
    x: 0.5, y: 3.0, w: 9, h: 0.6,
    fontSize: 24, color: "FFFFFF", align: "center"
  });

  slide.addShape(pres.shapes.RECTANGLE, {
    x: 2, y: 3.8, w: 6, h: 1.2,
    fill: { color: "1E1E1E" },
    line: { color: "444444", width: 1 }
  });
  slide.addText("models → service → screens → data flows → database", {
    x: 2, y: 3.8, w: 6, h: 1.2,
    fontSize: 14, color: "888888", align: "center", valign: "middle"
  });
}

// Save
pres.writeFile({ fileName: "C:\\ppt\\hoops_scoreboard_analysis.pptx" })
  .then(() => console.log("PPTX updated: C:\\ppt\\hoops_scoreboard_analysis.pptx"))
  .catch(err => console.error("Error:", err));