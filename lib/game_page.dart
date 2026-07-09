import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. MAIN GAME HUB / SELECTION MENU
// ==========================================
class GameHubPage extends StatelessWidget {
  const GameHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mind Break Hub', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Select a Mini-Game 🎮',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Take a quick break and reset your mind.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 40),

            // Game 1: Tic Tac Toe (Hard Mode Integrated)
            _buildGameCard(
              context,
              title: 'Tic-Tac-Toe',
              subtitle: 'Classic battle against the bot',
              icon: Icons.grid_3x3,
              color: Colors.amber[700]!,
              destination: const TicTacToePage(),
            ),
            const SizedBox(height: 16),

            // Game 2: Rock Paper Scissors
            _buildGameCard(
              context,
              title: 'Rock, Paper, Scissors',
              subtitle: 'Test your luck vs the computer',
              icon: Icons.front_hand,
              color: Colors.teal,
              destination: const RockPaperScissorsPage(),
            ),
            const SizedBox(height: 16),

            // Game 3: Guess the Number
            _buildGameCard(
              context,
              title: 'Guess the Number',
              subtitle: 'Find the secret 1-100 number',
              icon: Icons.pin,
              color: Colors.deepPurple,
              destination: const GuessNumberPage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget destination,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => destination)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. GAME: GUESS THE NUMBER
// ==========================================
class GuessNumberPage extends StatefulWidget {
  const GuessNumberPage({super.key});

  @override
  State<GuessNumberPage> createState() => _GuessNumberPageState();
}

class _GuessNumberPageState extends State<GuessNumberPage> {
  final TextEditingController _controller = TextEditingController();
  late int _secretNumber;
  int _attempts = 0;
  String _feedbackMessage = 'Enter a number between 1 and 100!';
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    setState(() {
      _secretNumber = Random().nextInt(100) + 1;
      _attempts = 0;
      _feedbackMessage = 'Enter a number between 1 and 100!';
      _isGameOver = false;
      _controller.clear();
    });
  }

  void _makeGuess() {
    final int? guess = int.tryParse(_controller.value.text);
    if (guess == null || guess < 1 || guess > 100) {
      setState(() {
        _feedbackMessage = '⚠️ Please enter a valid number (1-100).';
      });
      return;
    }

    setState(() {
      _attempts++;
      if (guess == _secretNumber) {
        _feedbackMessage = '🎉 Correct! You found it in $_attempts attempts!';
        _isGameOver = true;
      } else if (guess < _secretNumber) {
        _feedbackMessage = '📉 Too Low! Try a higher number.';
      } else {
        _feedbackMessage = '📈 Too High! Try a lower number.';
      }
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guess the Number'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🧠', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              _feedbackMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
            const SizedBox(height: 12),
            Text(
              'Total Attempts: $_attempts',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            if (!_isGameOver) ...[
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: '??',
                  hintStyle: const TextStyle(color: Colors.grey),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _makeGuess(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _makeGuess,
                child: const Text('Submit Guess', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ] else ...[
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _startNewGame,
                icon: const Icon(Icons.replay),
                label: const Text('Play Again', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3. GAME: ROCK, PAPER, SCISSORS
// ==========================================
class RockPaperScissorsPage extends StatefulWidget {
  const RockPaperScissorsPage({super.key});

  @override
  State<RockPaperScissorsPage> createState() => _RockPaperScissorsPageState();
}

class _RockPaperScissorsPageState extends State<RockPaperScissorsPage> {
  final List<Map<String, String>> choices = [
    {'name': 'Rock', 'emoji': '🪨'},
    {'name': 'Paper', 'emoji': '📄'},
    {'name': 'Scissors', 'emoji': '✂️'},
  ];

  String playerChoiceEmoji = '❓';
  String botChoiceEmoji = '❓';
  String resultText = 'Pick your move!';
  bool isPlaying = false;

  void play(String playerChoice) {
    if (isPlaying) return;

    setState(() {
      isPlaying = true;
      resultText = 'Bot is choosing... 🤖';
      playerChoiceEmoji = choices.firstWhere((c) => c['name'] == playerChoice)['emoji']!;
      botChoiceEmoji = '⏳';
    });

    Timer(const Duration(milliseconds: 500), () {
      final random = Random();
      final botChoiceMap = choices[random.nextInt(choices.length)];
      final botChoice = botChoiceMap['name']!;

      String result;
      if (playerChoice == botChoice) {
        result = "It's a Tie! 🤝";
      } else if ((playerChoice == 'Rock' && botChoice == 'Scissors') ||
          (playerChoice == 'Paper' && botChoice == 'Rock') ||
          (playerChoice == 'Scissors' && botChoice == 'Paper')) {
        result = 'You Win! 🎉';
      } else {
        result = 'Bot Wins! 🤖';
      }

      if (!mounted) return;
      setState(() {
        botChoiceEmoji = botChoiceMap['emoji']!;
        resultText = result;
        isPlaying = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rock Paper Scissors'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                resultText,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      const Text('You', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(playerChoiceEmoji, style: const TextStyle(fontSize: 64)),
                    ],
                  ),
                  const Text('VS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300, color: Colors.grey)),
                  Column(
                    children: [
                      const Text('Bot', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(botChoiceEmoji, style: const TextStyle(fontSize: 64)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 64),
              const Text('Make your move:', style: TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: choices.map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: Colors.teal.withOpacity(0.1),
                        foregroundColor: Colors.teal,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isPlaying ? null : () => play(item['name']!),
                      child: Text(item['emoji']!, style: const TextStyle(fontSize: 32)),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 4. GAME: TIC-TAC-TOE (WITH HARD MODE TOGGLE)
// ==========================================
class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key});

  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> {
  List<String> board = List.filled(9, '');
  bool isPlayerTurn = true;
  String winnerText = '';
  bool isBotThinking = false;
  bool isHardMode = false; 

  void handleTap(int index) {
    if (board[index] != '' || !isPlayerTurn || winnerText != '' || isBotThinking) return;

    setState(() {
      board[index] = 'X'; 
      isPlayerTurn = false;
      checkWinner();
    });

    if (winnerText == '') {
      setState(() {
        isBotThinking = true;
      });
      Timer(const Duration(milliseconds: 500), () {
        botMove();
      });
    }
  }

  void botMove() {
    if (winnerText != '') return;

    int targetMove = -1;

    if (isHardMode) {
      // Step 1: Check if bot can win immediately
      targetMove = _findWinningMove('O');

      // Step 2: Check if bot needs to block player
      if (targetMove == -1) {
        targetMove = _findWinningMove('X');
      }

      // Step 3: Take center if open
      if (targetMove == -1 && board[4] == '') {
        targetMove = 4;
      }
    }

    // Step 4: Random fallback move
    if (targetMove == -1) {
      List<int> emptyCells = [];
      for (int i = 0; i < board.length; i++) {
        if (board[i] == '') emptyCells.add(i);
      }

      if (emptyCells.isNotEmpty) {
        final random = Random();
        targetMove = emptyCells[random.nextInt(emptyCells.length)];
      }
    }

    if (targetMove != -1) {
      setState(() {
        board[targetMove] = 'O';
        isPlayerTurn = true;
        isBotThinking = false;
        checkWinner();
      });
    }
  }

  int _findWinningMove(String playerSymbol) {
    List<List<int>> winningLines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6]
    ];

    for (var line in winningLines) {
      int matchCount = 0;
      int emptyCount = 0;
      int blankIndex = -1;

      for (int index in line) {
        if (board[index] == playerSymbol) {
          matchCount++;
        } else if (board[index] == '') {
          emptyCount++;
          blankIndex = index;
        }
      }

      if (matchCount == 2 && emptyCount == 1) {
        return blankIndex;
      }
    }
    return -1;
  }

  void checkWinner() {
    List<List<int>> lines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6]
    ];

    for (var line in lines) {
      if (board[line[0]] != '' &&
          board[line[0]] == board[line[1]] &&
          board[line[0]] == board[line[2]]) {
        
        if (board[line[0]] == 'X') {
          winnerText = 'You Win! 🎉';
        } else {
          winnerText = 'Bot Wins! 🤖';
        }
        return;
      }
    }

    if (!board.contains('')) {
      winnerText = "It's a Tie! 🤝";
    }
  } 

  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      isPlayerTurn = true;
      isBotThinking = false;
      winnerText = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic-Tac-Toe', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isHardMode ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isHardMode ? "🔥 Mode: HARD" : "🌱 Mode: EASY",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isHardMode ? Colors.red[800] : Colors.green[800],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: isHardMode,
                    activeColor: Colors.red[700],
                    inactiveThumbColor: Colors.green[700],
                    onChanged: (value) {
                      setState(() {
                        isHardMode = value;
                        resetGame();
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            Text(
              winnerText.isNotEmpty
                  ? winnerText
                  : isBotThinking
                      ? "Bot is thinking... 🤖"
                      : "Your Turn (X)",
              style: TextStyle(
                fontSize: 24, 
                fontWeight: FontWeight.bold, 
                color: winnerText.contains('You') ? Colors.green[700] : Colors.amber[900],
              ),
            ),
            const SizedBox(height: 24),
            
            AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                itemCount: 9,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, 
                  crossAxisSpacing: 8, 
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () => handleTap(index),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDarkMode ? Colors.grey[700]! : Colors.amber[200]!,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          board[index],
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: board[index] == 'X' ? Colors.amber[800] : Colors.teal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: resetGame,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset Game', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}