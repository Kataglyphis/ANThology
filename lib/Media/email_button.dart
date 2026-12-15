import 'package:url_launcher/url_launcher.dart';
import 'package:material_ui/material_ui.dart';

class EMailButton extends StatefulWidget {
  const EMailButton({
    super.key,
    required this.title,
    required this.eMail,
    required this.firstName,
  });
  final String title;
  final String eMail;
  final String firstName;

  @override
  State<StatefulWidget> createState() => EMailButtonState();
}

class EMailButtonState extends State<EMailButton> {
  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      icon: const Icon(Icons.mail_outline),
      onPressed: () async {
        String email = Uri.encodeComponent(widget.eMail);
        String subject = Uri.encodeComponent("Awesome job offer");
        String body = Uri.encodeComponent("Hi ${widget.firstName}");
        //print(subject); //output: Hello%20Flutter
        Uri mail = Uri.parse("mailto:$email?subject=$subject&body=$body");
        if (await launchUrl(mail)) {
          //email app opened
        } else {
          //email app is not opened
        }
      },
      label: Text(widget.title),
    );
  }
}
