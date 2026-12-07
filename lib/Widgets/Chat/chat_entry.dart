/// One turn of a conversation as the chat widgets show it; the family's text contract names the roles.
enum ChatRole { system, user, assistant, tool }

/// Why an answer ended, as the text contract reports it.
enum ChatFinish { stop, length, cancelled }

/// The speed figures of one finished answer.
class ChatFigures {
  const ChatFigures({
    required this.completionTokens,
    required this.timeToFirstTokenMs,
    required this.decodeTokensPerSecond,
    required this.finish,
    this.thinkingChars = 0,
  });

  final int completionTokens;
  final double timeToFirstTokenMs;
  final double decodeTokensPerSecond;
  final ChatFinish finish;

  /// Characters the model spent thinking before it answered; the answer leaves them out.
  final int thinkingChars;
}

/// A message in the list; `streaming` while its text still grows.
class ChatEntry {
  const ChatEntry({
    required this.role,
    required this.text,
    this.streaming = false,
    this.figures,
    this.thinking = '',
  });

  final ChatRole role;
  final String text;
  final bool streaming;
  final ChatFigures? figures;

  /// The model's thinking, where its backend hands the text over; shown collapsed, on request.
  final String thinking;

  /// The same message with more text, a finished state, its figures or its thinking.
  ChatEntry copyWith({
    String? text,
    bool? streaming,
    ChatFigures? figures,
    String? thinking,
  }) => ChatEntry(
    role: role,
    text: text ?? this.text,
    streaming: streaming ?? this.streaming,
    figures: figures ?? this.figures,
    thinking: thinking ?? this.thinking,
  );
}
