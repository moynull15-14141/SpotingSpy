import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:photo_view/photo_view.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HtmlRenderer extends StatelessWidget {
  final String htmlContent;
  final BuildContext buildContext;

  const HtmlRenderer({
    super.key,
    required this.htmlContent,
    required this.buildContext,
  });

  @override
  Widget build(BuildContext context) {
    return Html(
      data: htmlContent,
      style: _getStyles(context),
      onLinkTap: (url, attributes, element) {
        // Handle link taps
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Link: $url')),
        );
      },
    );
  }

  Map<String, Style> _getStyles(BuildContext context) {
    return {
      "body": Style(
        margin: Margins.zero,
        padding: HtmlPaddings.zero,
      ),
      "p": Style(
        margin: Margins.symmetric(vertical: 16),
        fontSize: FontSize(15.5),
        lineHeight: LineHeight(2.0),
        color: Theme.of(context).textTheme.bodyMedium?.color,
        textAlign: TextAlign.justify,
        padding: HtmlPaddings.symmetric(vertical: 6),
      ),
      "h1": Style(
        fontSize: FontSize(32),
        fontWeight: FontWeight.w900,
        margin: Margins.symmetric(vertical: 20),
        color: Theme.of(context).colorScheme.primary,
        textAlign: TextAlign.left,
        padding: HtmlPaddings.only(bottom: 8),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            width: 2,
          ),
        ),
      ),
      "h2": Style(
        fontSize: FontSize(28),
        fontWeight: FontWeight.w800,
        margin: Margins.symmetric(vertical: 18),
        color: Theme.of(context).colorScheme.primary,
        padding: HtmlPaddings.only(bottom: 6),
        border: Border(
          bottom: BorderSide(
            color:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
            width: 1.5,
          ),
        ),
      ),
      "h3": Style(
        fontSize: FontSize(24),
        fontWeight: FontWeight.w700,
        margin: Margins.symmetric(vertical: 20),
        color: Theme.of(context).colorScheme.onSurface,
        padding: HtmlPaddings.only(left: 8, bottom: 8),
        border: Border(
          left: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 4,
          ),
        ),
      ),
      "h4": Style(
        fontSize: FontSize(20),
        fontWeight: FontWeight.w700,
        margin: Margins.symmetric(vertical: 14),
        color: Theme.of(context).colorScheme.onSurface,
      ),
      "h5": Style(
        fontSize: FontSize(18),
        fontWeight: FontWeight.w600,
        margin: Margins.symmetric(vertical: 12),
      ),
      "h6": Style(
        fontSize: FontSize(16),
        fontWeight: FontWeight.w600,
        margin: Margins.symmetric(vertical: 10),
      ),
      "ul": Style(
        margin: Margins.symmetric(vertical: 18),
        padding: HtmlPaddings.only(left: 28),
      ),
      "ol": Style(
        margin: Margins.symmetric(vertical: 18),
        padding: HtmlPaddings.only(left: 28),
      ),
      "li": Style(
        margin: Margins.only(bottom: 12),
        fontSize: FontSize(15.5),
        lineHeight: LineHeight(1.95),
        padding: HtmlPaddings.only(bottom: 4),
      ),
      "strong": Style(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
      "em": Style(
        fontStyle: FontStyle.italic,
        color: Theme.of(context).textTheme.bodyMedium?.color,
      ),
      "a": Style(
        color: Theme.of(context).colorScheme.primary,
        textDecoration: TextDecoration.underline,
        fontWeight: FontWeight.w600,
      ),
      "table": Style(
        margin: Margins.symmetric(vertical: 20),
      ),
      "th": Style(
        padding: HtmlPaddings.all(14),
        backgroundColor:
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        fontWeight: FontWeight.w700,
        fontSize: FontSize(15),
        textAlign: TextAlign.center,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      "td": Style(
        padding: HtmlPaddings.all(12),
        fontSize: FontSize(14.5),
        lineHeight: LineHeight(1.5),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 0.8,
        ),
        textAlign: TextAlign.center,
      ),
      "blockquote": Style(
        padding: HtmlPaddings.all(16),
        margin: Margins.symmetric(vertical: 18),
        border: Border(
          left: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 5,
          ),
        ),
        backgroundColor:
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        fontSize: FontSize(15),
        fontStyle: FontStyle.italic,
      ),
      "code": Style(
        backgroundColor: Theme.of(context).colorScheme.surface,
        padding: HtmlPaddings.symmetric(horizontal: 8, vertical: 4),
        fontFamily: 'monospace',
        fontSize: FontSize(13),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 0.5,
        ),
      ),
      "pre": Style(
        padding: HtmlPaddings.all(14),
        backgroundColor: Theme.of(context).colorScheme.surface,
        margin: Margins.symmetric(vertical: 16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      "hr": Style(
        margin: Margins.symmetric(vertical: 28),
        border: Border(
          top: BorderSide(
            color: Colors.grey.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
      ),
      "img": Style(
        margin: Margins.symmetric(vertical: 16),
        textAlign: TextAlign.center,
      ),
    };
  }
}

class ResponsiveImageViewer extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const ResponsiveImageViewer({
    super.key,
    required this.imageUrl,
    this.width = double.infinity,
    this.height = 300,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ZoomableImageScreen(imageUrl: imageUrl),
            fullscreenDialog: true,
          ),
        );
      },
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Theme.of(context).colorScheme.surface,
        ),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          errorWidget: (context, url, error) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  size: 40,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 8),
                Text(
                  'Image failed to load',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ZoomableImageScreen extends StatelessWidget {
  final String imageUrl;

  const ZoomableImageScreen({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: PhotoView(
        imageProvider: CachedNetworkImageProvider(imageUrl),
        minScale: PhotoViewComputedScale.contained * 0.8,
        maxScale: PhotoViewComputedScale.covered * 2,
        loadingBuilder: (context, event) => Center(
          child: CircularProgressIndicator(
            value: event == null
                ? 0
                : event.cumulativeBytesLoaded / (event.expectedTotalBytes ?? 1),
          ),
        ),
      ),
    );
  }
}
