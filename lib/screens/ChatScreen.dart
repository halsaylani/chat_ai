import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/ChatMessage.dart';
import 'package:provider/provider.dart';
import '../models/ThemeProvider.dart';
import 'package:flutter/cupertino.dart';
import 'package:heroicons/heroicons.dart';
import 'package:chat_ai/utils.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:markdown/markdown.dart' as MarkdownExtensionSet;

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _titleKey = GlobalKey();

  bool _isLoading = false;
  bool _isTyping = false;
  bool _shouldStop = false;
  bool _hasStartedChat = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {}); // Rebuilds to show/hide send button
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  final List<String> _suggestedPrompts = [
    "Plan, What is my plan for today",
    "Create, automated versioning for Flutter app",
    "What, is RAG and how does it work?",
    "How, to secure API endpoints in Laravel?",
  ];

  Future<String> askRag(String question) async {
    final response = await http.post(
      Uri.parse(
        'https://e4c7-2001-16a2-c3c0-126b-d-480-c-421f.ngrok-free.app/api/ask-rag',
      ), //
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'question': question,
        'email': 'alsaylanih@ksau-hs.edu.sa',
      }),
    );

    print('Response status: ${response.statusCode}');
    print('Raw body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['answer'] ?? 'No answer returned.';
    } else {
      throw Exception('Failed to fetch answer');
    }
  }

  void sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    HapticFeedback.heavyImpact();

    setState(() {
      _hasStartedChat = true;

      _messages.add(ChatMessage(text: text.trim(), isUser: true));
      _controller.clear();
      _isTyping = true;
      _shouldStop = false;
    });
    _jumpToBottom();

    _messages.add(ChatMessage(text: "🧠 Thinking...", isUser: false));
    int botIndex = _messages.length - 1;

    try {
      final fullAnswer = await askRag(text);
      String animatedText = '';

      for (int i = 0; i < fullAnswer.length; i++) {
        if (_shouldStop) break;

        await Future.delayed(const Duration(milliseconds: 35));
        animatedText += fullAnswer[i];

        if (i % 5 == 0) {
          // Limit haptic to every 5 characters to avoid overwhelming feedback
          HapticFeedback.lightImpact();
        }
        setState(() {
          _messages[botIndex] = ChatMessage(text: animatedText, isUser: false);
        });
        _scrollToBottom();
      }
    } catch (e) {
      setState(() {
        _messages[botIndex] = ChatMessage(text: "⚠️ Error: $e", isUser: false);
      });
    } finally {
      setState(() {
        _isTyping = false;
      });
    }
  }

  Widget buildMessage(ChatMessage message) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    final isThinking = message.text.trim() == "🧠 Thinking...";

    final containsTable =
        message.text.contains('|---') || message.text.contains('|');

    Widget markdownBody = MarkdownBody(
      extensionSet: MarkdownExtensionSet.ExtensionSet.gitHubWeb,
      data: message.text,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(
          color: themeProvider.textColor,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        a: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
        listBullet: TextStyle(
          // 👈 FIXED black list item numbers
          color: themeProvider.textColor,
          fontWeight: FontWeight.w600,
        ),
        h1: TextStyle(
          color: themeProvider.textColor,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        h2: TextStyle(
          color: themeProvider.textColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        h3: TextStyle(
          color: themeProvider.textColor,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        h4: TextStyle(
          color: themeProvider.textColor,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        code: TextStyle(
          backgroundColor: themeProvider.isDarkMode
              ? Colors.grey[900]
              : Colors.grey[300],
          color: Colors.deepPurpleAccent,
          fontFamily: 'monospace',
        ),
        tableHead: TextStyle(
          fontFamily: 'monospace', // Use a monospace font

          fontWeight: FontWeight.bold,
          color: themeProvider.textColor,
        ),
        tableBody: TextStyle(
          fontFamily: 'monospace', // Use a monospace font
          color: themeProvider.text2Color,
        ),
      ),
      onTapLink: (text, href, title) {
        if (href != null) {
          launchUrl(Uri.parse(href));
        }
      },
    );

    Widget renderedMarkdown;

    if (containsTable) {
      // ✅ Key fix: wrap in constraints + horizontal scroll
      renderedMarkdown = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width * 1.8,
          ),
          child: IntrinsicWidth(child: markdownBody),
        ),
      );
    } else {
      renderedMarkdown = markdownBody;
    }
    return Column(
      crossAxisAlignment: message.isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Align(
          alignment: message.isUser
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: message.isUser
                  ? themeProvider.cardColor
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: isThinking
                ? Shimmer.fromColors(
                    baseColor: themeProvider.text2Color.withOpacity(0.5),
                    highlightColor: themeProvider.textColor,
                    child: Text(
                      "🧠 Thinking...",
                      style: TextStyle(
                        color: themeProvider.textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : renderedMarkdown,
          ),
        ),
        // Show Copy Button only when not "🧠 Thinking..."
        if (message.text.trim() != "🧠 Thinking...")
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 6),
            child: Row(
              mainAxisAlignment: message.isUser
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                IconButton(
                  icon: HeroIcon(
                    HeroIcons.square2Stack,
                    style: HeroIconStyle
                        .outline, // Outlined icons are used by default.
                    size: 25,
                    color: themeProvider.text2Color,
                  ),

                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: message.text));
                    showTopSnackBar(context, 'Copied to clipboard', _titleKey);
                  },
                ),

                if (!message.isUser)
                  IconButton(
                    icon: HeroIcon(
                      HeroIcons.handThumbUp,
                      style: HeroIconStyle
                          .outline, // Outlined icons are used by default.
                      size: 25,
                      color: themeProvider.text2Color,
                    ),

                    onPressed: () {},
                  ),
                if (!message.isUser)
                  IconButton(
                    icon: HeroIcon(
                      HeroIcons.handThumbDown,
                      style: HeroIconStyle
                          .outline, // Outlined icons are used by default.
                      size: 25,
                      color: themeProvider.text2Color,
                    ),

                    onPressed: () {},
                  ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    var title = Padding(
      key: _titleKey,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Spacer(),
          IconButton(
            onPressed: () {
              setState(() {
                _messages.clear();
                _controller.clear();
                _hasStartedChat = false;
                _isTyping = false;
                _shouldStop = false;
              });
              _scrollController.jumpTo(0);
            },
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              backgroundColor: themeProvider.cardColor,
              splashFactory: NoSplash.splashFactory,
            ),
            icon: HeroIcon(
              HeroIcons.plus,
              style:
                  HeroIconStyle.outline, // Outlined icons are used by default.
              size: 25,
              color: themeProvider.text2Color,
            ),
          ),

          // themeProvider.isDarkMode
          //     ? ClipRRect(
          //         borderRadius: BorderRadius.circular(10),
          //         child: Image.asset('images/KSAU-HS_white.png', height: 40),
          //       )
          //     : ClipRRect(
          //         borderRadius: BorderRadius.circular(10),
          //         child: Image.asset('images/uni_logo_light.png', height: 40),
          //       ),
        ],
      ),
    );

    return GestureDetector(
      onTap: () => Util().hideKeyboard(context),
      child: SafeArea(
        bottom: false,
        child: Scaffold(
          backgroundColor: themeProvider.bgColor,
          body: Column(
            children: [
              title,
              SizedBox(height: 10),
              if (!_hasStartedChat)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // themeProvider.isDarkMode
                        //     ? ClipRRect(
                        //         borderRadius: BorderRadius.circular(10),
                        //         child: Image.asset(
                        //           'images/KSAU-HS_white.png',
                        //           height: 40,
                        //         ),
                        //       )
                        //     : ClipRRect(
                        //         borderRadius: BorderRadius.circular(10),
                        //         child: Image.asset(
                        //           'images/uni_logo_light.png',
                        //           height: 40,
                        //         ),
                        //       ),
                        Text(
                          "Hi,Hussain",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.textColor,
                          ),
                        ),
                        //const SizedBox(height: 16),
                        // Text(
                        //   "I'm EDU, AI Assistance.",
                        //   style: TextStyle(
                        //     fontSize: 24,
                        //     fontWeight: FontWeight.bold,
                        //     color: themeProvider.textColor,
                        //   ),
                        // ),
                        const SizedBox(height: 8),
                        Text(
                          "How can I assistance you today?",
                          style: TextStyle(
                            fontSize: 16,
                            color: themeProvider.text2Color,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) =>
                        buildMessage(_messages[index]),
                  ),
                ),

              // prefield prompt
              if (!_isTyping && _messages.isEmpty)
                SizedBox(
                  height: 70,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _suggestedPrompts.length,
                    itemBuilder: (context, index) {
                      final prompt = _suggestedPrompts[index];
                      final parts = prompt.split(',');
                      final title = parts.first.trim();
                      final subtitle = parts.length > 1 ? parts[1].trim() : '';
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeProvider.cardColor,
                            foregroundColor: themeProvider.textColor,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            sendMessage(prompt);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: themeProvider.text2Color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: themeProvider.cardColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    //TEXT FIELD with rounded style
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: themeProvider.cardColor,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TextField(
                        controller: _controller,
                        maxLines: 2,
                        expands: false,
                        style: TextStyle(
                          color: themeProvider.text2Color,
                          fontWeight: FontWeight.bold,
                        ),
                        cursorColor: themeProvider.btColor,
                        decoration: InputDecoration(
                          hintText: "Ask anything...",
                          hintStyle: TextStyle(color: themeProvider.text2Color),
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    // ICON ACTION ROW
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 12,
                        right: 12,
                        bottom: 12,
                      ),
                      child: Row(
                        children: [
                          const Spacer(),
                          IconButton(
                            icon: Icon(
                              CupertinoIcons.waveform_circle_fill,
                              color: _isTyping
                                  ? themeProvider.text2Color
                                  : (themeProvider.isDarkMode
                                        ? Colors.grey[300]
                                        : themeProvider.cardColor),
                              size: 40,
                            ),
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(40),
                              ),
                              splashFactory: NoSplash.splashFactory,
                            ),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: Icon(
                              _isTyping
                                  ? Icons.stop_circle
                                  : CupertinoIcons.arrow_up_circle_fill,
                              color: _isTyping
                                  ? themeProvider.text2Color
                                  : (themeProvider.isDarkMode
                                        ? Colors.grey[300]
                                        : themeProvider.cardColor),
                              size: 40,
                            ),
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(40),
                              ),
                              splashFactory: NoSplash.splashFactory,
                            ),
                            onPressed: () {
                              HapticFeedback.heavyImpact();

                              if (_isTyping) {
                                setState(() {
                                  _shouldStop = true;
                                  _isTyping = false;
                                });
                              } else if (_controller.text.isNotEmpty) {
                                sendMessage(_controller.text);

                                Util().hideKeyboard(context);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100), // adjust speed here
          curve: Curves.easeOut, // smooth effect
        );
      }
    });
  }

  void showTopSnackBar(
    BuildContext context,
    String message,
    GlobalKey anchorKey,
  ) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final overlay = Overlay.of(context);

    final renderBox =
        anchorKey.currentContext?.findRenderObject() as RenderBox?;
    final offset = renderBox?.localToGlobal(Offset.zero);
    final belowTitle =
        (offset?.dy ?? MediaQuery.of(context).padding.top) +
        renderBox!.size.height +
        8;

    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: belowTitle,
        left: 20,
        right: 20,
        child: Material(
          elevation: 10,
          borderRadius: BorderRadius.circular(10),
          color: Colors.transparent,
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: themeProvider.cardColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: themeProvider.text2Color),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HeroIcon(
                  HeroIcons.checkCircle,
                  style: HeroIconStyle
                      .outline, // Outlined icons are used by default.
                  size: 25,
                  color: themeProvider.text2Color,
                ),
                SizedBox(width: 20),
                Text(
                  message,
                  style: TextStyle(
                    color: themeProvider.text2Color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(Duration(seconds: 2)).then((_) => overlayEntry.remove());
  }
}
