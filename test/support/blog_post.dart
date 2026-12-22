import 'package:anthology/blog_page_config.dart';

/// A post as an app's blog settings give it.
BlogPageConfig blogPost(
  String route,
  String title,
  String date, {
  String? image,
}) => BlogPageConfig.fromJsonFile(<String, dynamic>{
  'routingName': route,
  'shortDescriptionEN': title,
  'shortDescriptionDE': title,
  'filePath': 'assets/documents/blog$route.md',
  'imageDir': 'assets/images$route',
  'githubRepo': 'repo',
  'landingPageEntryImagePath': image ?? 'assets/images$route/entry.jpg',
  'lastModified': date,
  'fileTitle': 'post.pdf',
  'fileAdditionalInfo': 'PDF',
  'fileBaseDir': 'assets/documents/blog/',
});
