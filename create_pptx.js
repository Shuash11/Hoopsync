const pptxgen = require("pptxgenjs");

let pres = new pptxgen();
pres.layout = "LAYOUT_16x9";
pres.title = "Hoops Scoreboard Pro - Performance Fix Analysis";
pres.author = "Code Analysis";

// Helper: Create title slide
function addTitleSlide(title, subtitle) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };
  slide.addText(title, {
    x: 0.5, y: 2, w: 9, h: 1,
    fontSize: 40, bold: true, color: "FF8C00", align: "center"
  });
  if (subtitle) {
    slide.addText(subtitle, {
      x: 0.5, y: 3.2, w: 9, h: 0.6,
      fontSize: 18, color: "FFFFFF", align: "center"
    });
  }
  return slide;
}

// Helper: Create section header slide
function addSectionSlide(title) {
  let slide = pres.addSlide();
  slide.background = { color: "1A1A1A" };
  slide.addText(title, {
    x: 0.5, y: 2.2, w: 9, h: 1,
    fontSize: 36, bold: true, color: "FF8C00", align: "center"
  });
  return slide;
}

// Helper: Create content slide with code
function addCodeSlide(title, bulletPoints, codeText, codeNote) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };

  slide.addText(title, {
    x: 0.5, y: 0.3, w: 9, h: 0.6,
    fontSize: 26, bold: true, color: "FF8C00"
  });

  if (bulletPoints) {
    let bulletText = bulletPoints.map((b, i) => ({
      text: b,
      options: { bullet: true, breakLine: i < bulletPoints.length - 1, color: "FFFFFF" }
    }));
    slide.addText(bulletText, {
      x: 0.4, y: 1.0, w: 4.2, h: 4.2,
      fontSize: 13, color: "FFFFFF", valign: "top"
    });
  }

  slide.addShape(pres.shapes.RECTANGLE, {
    x: 4.8, y: 1.0, w: 5.0, h: 4.2,
    fill: { color: "1E1E1E" },
    line: { color: "333333", width: 1 }
  });

  slide.addText(codeText, {
    x: 5.0, y: 1.1, w: 4.6, h: 3.9,
    fontSize: 9, color: "D4D4D4", valign: "top",
    fontFace: "Courier New"
  });

  if (codeNote) {
    slide.addText(codeNote, {
      x: 5.0, y: 5.15, w: 4.6, h: 0.35,
      fontSize: 9, color: "FF8C00", italic: true, fontFace: "Courier New"
    });
  }

  return slide;
}

// Helper: Create flow diagram slide
function addFlowSlide(title, steps) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };

  slide.addText(title, {
    x: 0.5, y: 0.3, w: 9, h: 0.6,
    fontSize: 26, bold: true, color: "FF8C00"
  });

  let yPos = 1.2;
  steps.forEach((step) => {
    slide.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x: 0.8, y: yPos, w: 8.4, h: 0.75,
      fill: { color: "1E1E1E" },
      line: { color: step.highlight ? "FF8C00" : "444444", width: step.highlight ? 2 : 1 },
      rectRadius: 0.05
    });

    slide.addShape(pres.shapes.OVAL, {
      x: 0.95, y: yPos + 0.125, w: 0.5, h: 0.5,
      fill: { color: step.highlight ? "FF8C00" : "444444" }
    });
    slide.addText(step.num, {
      x: 0.95, y: yPos + 0.125, w: 0.5, h: 0.5,
      fontSize: 14, bold: true, color: "0D0D0D", align: "center", valign: "middle"
    });

    slide.addText(step.text, {
      x: 1.6, y: yPos, w: 7.4, h: 0.75,
      fontSize: 14, color: "FFFFFF", valign: "middle"
    });

    yPos += 0.9;
  });

  return slide;
}

// Helper: Before/After comparison slide
function addComparisonSlide(title, beforePoints, afterPoints) {
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };

  slide.addText(title, {
    x: 0.5, y: 0.3, w: 9, h: 0.6,
    fontSize: 26, bold: true, color: "FF8C00"
  });

  // Before column
  slide.addShape(pres.shapes.RECTANGLE, {
    x: 0.4, y: 1.0, w: 4.4, h: 4.2,
    fill: { color: "2D1A1A" },
    line: { color: "AA4444", width: 1 }
  });
  slide.addText("BEFORE (Laggy)", {
    x: 0.5, y: 1.1, w: 4.2, h: 0.4,
    fontSize: 14, bold: true, color: "FF6666"
  });
  let beforeText = beforePoints.map((b, i) => ({
    text: b,
    options: { bullet: true, breakLine: i < beforePoints.length - 1, color: "FF9999" }
  }));
  slide.addText(beforeText, {
    x: 0.5, y: 1.55, w: 4.2, h: 3.5,
    fontSize: 12, color: "FF9999", valign: "top"
  });

  // After column
  slide.addShape(pres.shapes.RECTANGLE, {
    x: 5.2, y: 1.0, w: 4.4, h: 4.2,
    fill: { color: "1A2D1A" },
    line: { color: "44AA44", width: 1 }
  });
  slide.addText("AFTER (Optimized)", {
    x: 5.3, y: 1.1, w: 4.2, h: 0.4,
    fontSize: 14, bold: true, color: "66FF66"
  });
  let afterText = afterPoints.map((b, i) => ({
    text: b,
    options: { bullet: true, breakLine: i < afterPoints.length - 1, color: "99FF99" }
  }));
  slide.addText(afterText, {
    x: 5.3, y: 1.55, w: 4.2, h: 3.5,
    fontSize: 12, color: "99FF99", valign: "top"
  });

  return slide;
}

// ============ SLIDES ============

addTitleSlide("Hoops Scoreboard Pro", "Performance Fix Analysis");

// Slide 2: Overview
{
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };
  slide.addText("What We Fixed", {
    x: 0.5, y: 0.3, w: 9, h: 0.6,
    fontSize: 28, bold: true, color: "FF8C00"
  });

  let bullets = [
    "Timer triggered full-screen rebuild every second",
    "TeamCard used LayoutBuilder + FittedBox (expensive combo)",
    "MediaQuery calculations on every build",
    "Foul color recalculated on every build",
    "Multiple unused static fields"
  ];
  slide.addText(
    bullets.map((b, i) => ({ text: b, options: { bullet: true, breakLine: i < bullets.length - 1, color: "FFFFFF" } })),
    { x: 0.5, y: 1.1, w: 9, h: 2.5, fontSize: 16, color: "FFFFFF", paraSpaceAfter: 8 }
  );
}

addComparisonSlide(
  "Before vs After - Architecture",
  [
    "Timer in parent Widget",
    "setState() rebuilds entire screen",
    "TeamCard has LayoutBuilder",
    "MediaQuery on every build",
    "No state isolation"
  ],
  [
    "Timer + ValueNotifier pattern",
    "Only target widgets rebuild",
    "TeamCard uses simple FittedBox",
    "Fixed const values",
    "ValueListenableBuilder isolates"
  ]
);

// Slide 4: ValueNotifier Pattern
addCodeSlide(
  "New Architecture - ValueNotifier + ValueListenableBuilder",
  [
    "ValueNotifier holds game time and shot clock",
    "Timer updates ValueNotifier, not setState",
    "ValueListenableBuilder only rebuilds its child",
    "Parent screen doesn't rebuild on timer tick",
    "Isolated, efficient updates"
  ],
 `// In ScoreboardScreen
late final ValueNotifier<Duration> _gameTimeNotifier;
late final ValueNotifier<int> _shotClockNotifier;

void _startTimer() {
  _timer = Timer.periodic(const Duration(seconds: 1), (_) {
    final newGameTime = _gameTimeNotifier.value - 1.seconds;
    _gameTimeNotifier.value = newGameTime;  // NOT setState!
  });
}

// In build():
ValueListenableBuilder<Duration>(
  valueListenable: _gameTimeNotifier,
  builder: (context, gameTime, child) {
    return GameClockWidget(gameTime: gameTime, ...);
  },
)`,
  "scoreboard_screen.dart - Key pattern"
);

// Slide 5: GameClockWidget
addCodeSlide(
  "GameClockWidget - Simple StatelessWidget",
  [
    "Takes gameTime and isExpired as props",
    "No internal state - pure rendering",
    "Only rebuilds when ValueNotifier notifies",
    "Has its own _formatTime method"
  ],
 `class GameClockWidget extends StatelessWidget {
  final Duration gameTime;
  final bool isExpired;

  const GameClockWidget({
    super.key,
    required this.gameTime,
    required this.isExpired,
  });

  String _formatTime(Duration d) =>
    "\${d.inMinutes.remainder(60).toString().padLeft(2, '0')}"
    ":\${(d.inSeconds.remainder(60)).toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isExpired)
          const Text("QUARTER OVER", style: TextStyle(color: Colors.redAccent, ...)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _formatTime(gameTime),
            style: TextStyle(
              fontSize: 65, fontFamily: 'Courier',
              color: isExpired ? Colors.red : Color(0xFFFF8C00),
            ),
          ),
        ),
      ],
    );
  }
}`,
  "clock_widgets.dart - Simplified widget"
);

addComparisonSlide(
  "TeamCard - Before vs After",
  [
    "Had LayoutBuilder in build()",
    "Calculated fontSize dynamically",
    "Used MediaQuery for scaling",
    "foulColor calculated per build",
    "_iconSize field was unused"
  ],
  [
    "No LayoutBuilder",
    "Fixed fontSize: 120",
    "No MediaQuery calls",
    "static const colors",
    "Removed unused fields"
  ]
);

// Slide 7: TeamCard Optimized
addCodeSlide(
  "TeamCard - Optimized Version",
  [
    "Removed LayoutBuilder - was causing recalculations",
    "Fixed score font size at 120 (FittedBox scales)",
    "Static const colors for foul states",
    "Fixed icon sizes (no dynamic calculations)",
    "No per-build MediaQuery calls"
  ],
 `class TeamCard extends StatelessWidget {
  static const Color _foulColor5 = Colors.red;
  static const Color _foulColorDefault = Colors.amber;
  static const double _minIconSize = 16;

  @override
  Widget build(BuildContext context) {
    final foulColor = fouls >= 5 ? _foulColor5 : _foulColorDefault;

    return Column(
      children: [
        // Team name, score card with fixed fontSize: 120
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                "\$score",
                style: const TextStyle(
                  fontSize: 120,  // Fixed size
                  fontFamily: 'Courier',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        // Foul indicator with static colors
        GestureDetector(
          onTap: onFoulAdd,
          child: Container(
            decoration: BoxDecoration(
              color: foulColor.withAlpha(25),
              border: Border.all(color: foulColor, width: 1.5),
            ),
            child: Text("FOULS: \$fouls", style: TextStyle(color: foulColor)),
          ),
        ),
      ],
    );
  }
}`,
  "team_card.dart - Current version"
);

// Slide 8: Timer Flow
addFlowSlide("Timer Tick Flow (Before vs After)", [
  { num: "1", text: "TIMER TICK -> Before: setState() -> entire screen rebuild", highlight: true },
  { num: "2", text: "TIMER TICK -> After: _gameTimeNotifier.value = newTime", highlight: false },
  { num: "3", text: "ValueListenableBuilder detects change", highlight: false },
  { num: "4", text: "Only GameClockWidget rebuilds", highlight: true },
  { num: "5", text: "TeamCards, buttons, history sheet - NOT rebuilt", highlight: false }
]);

// Slide 9: Flutter Analyze Results
{
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };
  slide.addText("Flutter Analyze - Before & After", {
    x: 0.5, y: 0.3, w: 9, h: 0.6,
    fontSize: 26, bold: true, color: "FF8C00"
  });

  // Before issues
  slide.addShape(pres.shapes.RECTANGLE, {
    x: 0.4, y: 1.0, w: 4.4, h: 3.8,
    fill: { color: "2D1A1A" },
    line: { color: "AA4444", width: 1 }
  });
  slide.addText("BEFORE - 6 issues", {
    x: 0.5, y: 1.1, w: 4.2, h: 0.4,
    fontSize: 14, bold: true, color: "FF6666"
  });
  let beforeIssues = [
    "Unused import: dart:async",
    "Unused: _formatTime function",
    "Unused: _statusStyle field",
    "Unused: _foulStatusStyle field",
    "Unused: _shotClockStatusStyle field",
    "Unused: _iconSize field"
  ];
  slide.addText(
    beforeIssues.map((b, i) => ({ text: b, options: { bullet: true, breakLine: i < beforeIssues.length - 1, color: "FF9999" } })),
    { x: 0.5, y: 1.55, w: 4.2, h: 3.0, fontSize: 11, color: "FF9999" }
  );

  // After
  slide.addShape(pres.shapes.RECTANGLE, {
    x: 5.2, y: 1.0, w: 4.4, h: 3.8,
    fill: { color: "1A2D1A" },
    line: { color: "44AA44", width: 1 }
  });
  slide.addText("AFTER - 0 issues", {
    x: 5.3, y: 1.1, w: 4.2, h: 0.4,
    fontSize: 14, bold: true, color: "66FF66"
  });
  slide.addText("No issues found!", {
    x: 5.3, y: 1.6, w: 4.2, h: 0.5,
    fontSize: 18, color: "66FF66", valign: "middle"
  });

  slide.addText("flutter analyze", {
    x: 5.3, y: 2.3, w: 4.2, h: 0.4,
    fontSize: 12, color: "888888", italic: true
  });
}

// Slide 10: Key Takeaways
{
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };
  slide.addText("Key Takeaways", {
    x: 0.5, y: 0.3, w: 9, h: 0.6,
    fontSize: 28, bold: true, color: "FF8C00"
  });

  let bullets = [
    "ValueNotifier + ValueListenableBuilder isolates rebuilds",
    "Timer should update ValueNotifier, not call setState()",
    "Avoid LayoutBuilder in frequently rebuilding widgets",
    "Use static const for colors and fixed values",
    "Remove unused code - keeps analysis clean",
    "Only the widget that needs to rebuild should rebuild"
  ];
  slide.addText(
    bullets.map((b, i) => ({ text: b, options: { bullet: true, breakLine: i < bullets.length - 1, color: "FFFFFF" } })),
    { x: 0.5, y: 1.1, w: 9, h: 3.5, fontSize: 18, color: "FFFFFF", paraSpaceAfter: 12 }
  );
}

// End slide
{
  let slide = pres.addSlide();
  slide.background = { color: "0D0D0D" };
  slide.addText("App is now", {
    x: 0.5, y: 1.8, w: 9, h: 0.6,
    fontSize: 24, color: "888888", align: "center"
  });
  slide.addText("Smoother & Faster", {
    x: 0.5, y: 2.4, w: 9, h: 1,
    fontSize: 44, bold: true, color: "66FF66", align: "center"
  });
  slide.addText("No more full-screen rebuilds on every timer tick", {
    x: 0.5, y: 3.5, w: 9, h: 0.5,
    fontSize: 16, color: "888888", align: "center"
  });
}

// Save
pres.writeFile({ fileName: "C:\\ppt\\hoops_scoreboard_analysis.pptx" })
  .then(() => console.log("PPTX updated: C:\\ppt\\hoops_scoreboard_analysis.pptx"))
  .catch(err => console.error("Error:", err));