import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Gizlilik Politikası',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).iconTheme.color),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildParagraph(
            'Param Cepte ("Uygulama") olarak gizliliğinize önem veriyoruz. Bu Gizlilik Politikası, uygulamamızı kullanırken verilerinizin nasıl işlendiğini açıklar.',
            context,
          ),
          _buildHeading('1. Toplanan Veriler', context),
          _buildParagraph(
            'Uygulamamız, abonelik bilgileri, fiyatlar, tarihler ve kategoriler gibi girdiğiniz verileri **sadece cihazınızda yerel olarak (Local Storage)** saklar. ',
            context,
          ),
          _buildHeading('2. Veri Kullanımı ve Paylaşımı', context),
          _buildParagraph(
            'Verileriniz sunucularımıza gönderilmez veya üçüncü taraflarla paylaşılmaz. Yedekleme özelliği kullanıldığında, oluşturulan yedek dosyası sizin kontrolünüzdedir ve sadece sizin seçtiğiniz platformlar aracılığıyla paylaşılır.',
            context,
          ),
          _buildHeading('3. İzinler', context),
          _buildParagraph(
            '- **Bildirimler:** Ödeme hatırlatmaları göndermek için kullanılır.\n- **Depolama:** Yedekleme dosyalarını oluşturmak ve geri yüklemek için gerekli olabilir.',
            context,
          ),
          _buildHeading('4. İletişim', context),
          _buildParagraph(
            'Herhangi bir sorunuz varsa, geliştirici ile iletişime geçebilirsiniz.',
            context,
          ),
          const SizedBox(height: 30),
          Center(
            child: Text(
              'Son Güncelleme: 06.12.2025',
              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeading(String text, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.titleLarge?.color,
        ),
      ),
    );
  }

  Widget _buildParagraph(String text, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: Theme.of(context).textTheme.bodyMedium?.color,
          height: 1.5,
        ),
      ),
    );
  }
}
