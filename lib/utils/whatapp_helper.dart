import 'package:url_launcher/url_launcher.dart';

void sendWhatsapp(String phone, String name, String service) async {
  final message =
      "Halo $name 👋\n\nAntrian Anda di Java Barbershop "
      "untuk layanan $service sudah waktunya ✂️\n\nTerima kasih 🙏";

  final url = "https://wa.me/$phone?text=${Uri.encodeComponent(message)}";
  await launchUrl(Uri.parse(url),
      mode: LaunchMode.externalApplication);
}
