import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class Country {
  final String name;
  final String flag;
  final String code;
  final String dialCode;

  const Country({
    required this.name,
    required this.flag,
    required this.code,
    required this.dialCode,
  });
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

enum LoginStep { phone, otp, profile }

class LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _statusController = TextEditingController();

  LoginStep _step = LoginStep.phone;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  String? _qrUrl; // URL du QR code pour Google Authenticator

  // Liste complète des pays du monde
  final List<Country> _countries = const [
    Country(name: 'Afghanistan', flag: '🇦🇫', code: 'AF', dialCode: '+93'),
    Country(name: 'Albanie', flag: '🇦🇱', code: 'AL', dialCode: '+355'),
    Country(name: 'Algérie', flag: '🇩🇿', code: 'DZ', dialCode: '+213'),
    Country(name: 'Andorre', flag: '🇦🇩', code: 'AD', dialCode: '+376'),
    Country(name: 'Angola', flag: '🇦🇴', code: 'AO', dialCode: '+244'),
    Country(
      name: 'Antigua-et-Barbuda',
      flag: '🇦🇬',
      code: 'AG',
      dialCode: '+1',
    ),
    Country(name: 'Argentine', flag: '🇦🇷', code: 'AR', dialCode: '+54'),
    Country(name: 'Arménie', flag: '🇦🇲', code: 'AM', dialCode: '+374'),
    Country(name: 'Australie', flag: '🇦🇺', code: 'AU', dialCode: '+61'),
    Country(name: 'Autriche', flag: '🇦🇹', code: 'AT', dialCode: '+43'),
    Country(name: 'Azerbaïdjan', flag: '🇦🇿', code: 'AZ', dialCode: '+994'),
    Country(name: 'Bahamas', flag: '🇧🇸', code: 'BS', dialCode: '+1'),
    Country(name: 'Bahreïn', flag: '🇧🇭', code: 'BH', dialCode: '+973'),
    Country(name: 'Bangladesh', flag: '🇧🇩', code: 'BD', dialCode: '+880'),
    Country(name: 'Barbade', flag: '🇧🇧', code: 'BB', dialCode: '+1'),
    Country(name: 'Belgique', flag: '🇧🇪', code: 'BE', dialCode: '+32'),
    Country(name: 'Belize', flag: '🇧🇿', code: 'BZ', dialCode: '+501'),
    Country(name: 'Bénin', flag: '🇧🇯', code: 'BJ', dialCode: '+229'),
    Country(name: 'Bhoutan', flag: '🇧🇹', code: 'BT', dialCode: '+975'),
    Country(name: 'Biélorussie', flag: '🇧🇾', code: 'BY', dialCode: '+375'),
    Country(name: 'Birmanie', flag: '🇲🇲', code: 'MM', dialCode: '+95'),
    Country(name: 'Bolivie', flag: '🇧🇴', code: 'BO', dialCode: '+591'),
    Country(
      name: 'Bosnie-Herzégovine',
      flag: '🇧🇦',
      code: 'BA',
      dialCode: '+387',
    ),
    Country(name: 'Botswana', flag: '🇧🇼', code: 'BW', dialCode: '+267'),
    Country(name: 'Brésil', flag: '🇧🇷', code: 'BR', dialCode: '+55'),
    Country(name: 'Brunei', flag: '🇧🇳', code: 'BN', dialCode: '+673'),
    Country(name: 'Bulgarie', flag: '🇧🇬', code: 'BG', dialCode: '+359'),
    Country(name: 'Burkina Faso', flag: '🇧🇫', code: 'BF', dialCode: '+226'),
    Country(name: 'Burundi', flag: '🇧🇮', code: 'BI', dialCode: '+257'),
    Country(name: 'Cambodge', flag: '🇰🇭', code: 'KH', dialCode: '+855'),
    Country(name: 'Cameroun', flag: '🇨🇲', code: 'CM', dialCode: '+237'),
    Country(name: 'Canada', flag: '🇨🇦', code: 'CA', dialCode: '+1'),
    Country(name: 'Cap-Vert', flag: '🇨🇻', code: 'CV', dialCode: '+238'),
    Country(name: 'Chili', flag: '🇨🇱', code: 'CL', dialCode: '+56'),
    Country(name: 'Chine', flag: '🇨🇳', code: 'CN', dialCode: '+86'),
    Country(name: 'Chypre', flag: '🇨🇾', code: 'CY', dialCode: '+357'),
    Country(name: 'Colombie', flag: '🇨🇴', code: 'CO', dialCode: '+57'),
    Country(name: 'Comores', flag: '🇰🇲', code: 'KM', dialCode: '+269'),
    Country(name: 'Corée du Nord', flag: '🇰🇵', code: 'KP', dialCode: '+850'),
    Country(name: 'Corée du Sud', flag: '🇰🇷', code: 'KR', dialCode: '+82'),
    Country(name: 'Costa Rica', flag: '🇨🇷', code: 'CR', dialCode: '+506'),
    Country(name: 'Côte d\'Ivoire', flag: '🇨🇮', code: 'CI', dialCode: '+225'),
    Country(name: 'Croatie', flag: '🇭🇷', code: 'HR', dialCode: '+385'),
    Country(name: 'Cuba', flag: '🇨🇺', code: 'CU', dialCode: '+53'),
    Country(name: 'Danemark', flag: '🇩🇰', code: 'DK', dialCode: '+45'),
    Country(name: 'Djibouti', flag: '🇩🇯', code: 'DJ', dialCode: '+253'),
    Country(name: 'Dominique', flag: '🇩🇲', code: 'DM', dialCode: '+1'),
    Country(name: 'Égypte', flag: '🇪🇬', code: 'EG', dialCode: '+20'),
    Country(
      name: 'Émirats arabes unis',
      flag: '🇦🇪',
      code: 'AE',
      dialCode: '+971',
    ),
    Country(name: 'Équateur', flag: '🇪🇨', code: 'EC', dialCode: '+593'),
    Country(name: 'Érythrée', flag: '🇪🇷', code: 'ER', dialCode: '+291'),
    Country(name: 'Espagne', flag: '🇪🇸', code: 'ES', dialCode: '+34'),
    Country(name: 'Estonie', flag: '🇪🇪', code: 'EE', dialCode: '+372'),
    Country(name: 'Eswatini', flag: '🇸🇿', code: 'SZ', dialCode: '+268'),
    Country(name: 'États-Unis', flag: '🇺🇸', code: 'US', dialCode: '+1'),
    Country(name: 'Éthiopie', flag: '🇪🇹', code: 'ET', dialCode: '+251'),
    Country(name: 'Fidji', flag: '🇫🇯', code: 'FJ', dialCode: '+679'),
    Country(name: 'Finlande', flag: '🇫🇮', code: 'FI', dialCode: '+358'),
    Country(name: 'France', flag: '🇫🇷', code: 'FR', dialCode: '+33'),
    Country(name: 'Gabon', flag: '🇬🇦', code: 'GA', dialCode: '+241'),
    Country(name: 'Gambie', flag: '🇬🇲', code: 'GM', dialCode: '+220'),
    Country(name: 'Géorgie', flag: '🇬🇪', code: 'GE', dialCode: '+995'),
    Country(name: 'Ghana', flag: '🇬🇭', code: 'GH', dialCode: '+233'),
    Country(name: 'Grèce', flag: '🇬🇷', code: 'GR', dialCode: '+30'),
    Country(name: 'Grenade', flag: '🇬🇩', code: 'GD', dialCode: '+1'),
    Country(name: 'Guatemala', flag: '🇬🇹', code: 'GT', dialCode: '+502'),
    Country(name: 'Guinée', flag: '🇬🇳', code: 'GN', dialCode: '+224'),
    Country(
      name: 'Guinée équatoriale',
      flag: '🇬🇶',
      code: 'GQ',
      dialCode: '+240',
    ),
    Country(name: 'Guinée-Bissau', flag: '🇬🇼', code: 'GW', dialCode: '+245'),
    Country(name: 'Guyana', flag: '🇬🇾', code: 'GY', dialCode: '+592'),
    Country(name: 'Haïti', flag: '🇭🇹', code: 'HT', dialCode: '+509'),
    Country(name: 'Honduras', flag: '🇭🇳', code: 'HN', dialCode: '+504'),
    Country(name: 'Hongrie', flag: '🇭🇺', code: 'HU', dialCode: '+36'),
    Country(name: 'Îles Cook', flag: '🇨🇰', code: 'CK', dialCode: '+682'),
    Country(name: 'Îles Marshall', flag: '🇲🇭', code: 'MH', dialCode: '+692'),
    Country(name: 'Inde', flag: '🇮🇳', code: 'IN', dialCode: '+91'),
    Country(name: 'Indonésie', flag: '🇮🇩', code: 'ID', dialCode: '+62'),
    Country(name: 'Irak', flag: '🇮🇶', code: 'IQ', dialCode: '+964'),
    Country(name: 'Iran', flag: '🇮🇷', code: 'IR', dialCode: '+98'),
    Country(name: 'Irlande', flag: '🇮🇪', code: 'IE', dialCode: '+353'),
    Country(name: 'Islande', flag: '🇮🇸', code: 'IS', dialCode: '+354'),
    Country(name: 'Israël', flag: '🇮🇱', code: 'IL', dialCode: '+972'),
    Country(name: 'Italie', flag: '🇮🇹', code: 'IT', dialCode: '+39'),
    Country(name: 'Jamaïque', flag: '🇯🇲', code: 'JM', dialCode: '+1'),
    Country(name: 'Japon', flag: '🇯🇵', code: 'JP', dialCode: '+81'),
    Country(name: 'Jordanie', flag: '🇯🇴', code: 'JO', dialCode: '+962'),
    Country(name: 'Kazakhstan', flag: '🇰🇿', code: 'KZ', dialCode: '+7'),
    Country(name: 'Kenya', flag: '🇰🇪', code: 'KE', dialCode: '+254'),
    Country(name: 'Kirghizistan', flag: '🇰🇬', code: 'KG', dialCode: '+996'),
    Country(name: 'Kiribati', flag: '🇰🇮', code: 'KI', dialCode: '+686'),
    Country(name: 'Koweït', flag: '🇰🇼', code: 'KW', dialCode: '+965'),
    Country(name: 'Laos', flag: '🇱🇦', code: 'LA', dialCode: '+856'),
    Country(name: 'Lesotho', flag: '🇱🇸', code: 'LS', dialCode: '+266'),
    Country(name: 'Lettonie', flag: '🇱🇻', code: 'LV', dialCode: '+371'),
    Country(name: 'Liban', flag: '🇱🇧', code: 'LB', dialCode: '+961'),
    Country(name: 'Libéria', flag: '🇱🇷', code: 'LR', dialCode: '+231'),
    Country(name: 'Libye', flag: '🇱🇾', code: 'LY', dialCode: '+218'),
    Country(name: 'Liechtenstein', flag: '🇱🇮', code: 'LI', dialCode: '+423'),
    Country(name: 'Lituanie', flag: '🇱🇹', code: 'LT', dialCode: '+370'),
    Country(name: 'Luxembourg', flag: '🇱🇺', code: 'LU', dialCode: '+352'),
    Country(
      name: 'Macédoine du Nord',
      flag: '🇲🇰',
      code: 'MK',
      dialCode: '+389',
    ),
    Country(name: 'Madagascar', flag: '🇲🇬', code: 'MG', dialCode: '+261'),
    Country(name: 'Malaisie', flag: '🇲🇾', code: 'MY', dialCode: '+60'),
    Country(name: 'Malawi', flag: '🇲🇼', code: 'MW', dialCode: '+265'),
    Country(name: 'Maldives', flag: '🇲🇻', code: 'MV', dialCode: '+960'),
    Country(name: 'Mali', flag: '🇲🇱', code: 'ML', dialCode: '+223'),
    Country(name: 'Malte', flag: '🇲🇹', code: 'MT', dialCode: '+356'),
    Country(name: 'Maroc', flag: '🇲🇦', code: 'MA', dialCode: '+212'),
    Country(name: 'Maurice', flag: '🇲🇺', code: 'MU', dialCode: '+230'),
    Country(name: 'Mauritanie', flag: '🇲🇷', code: 'MR', dialCode: '+222'),
    Country(name: 'Mexique', flag: '🇲🇽', code: 'MX', dialCode: '+52'),
    Country(name: 'Micronésie', flag: '🇫🇲', code: 'FM', dialCode: '+691'),
    Country(name: 'Moldavie', flag: '🇲🇩', code: 'MD', dialCode: '+373'),
    Country(name: 'Monaco', flag: '🇲🇨', code: 'MC', dialCode: '+377'),
    Country(name: 'Mongolie', flag: '🇲🇳', code: 'MN', dialCode: '+976'),
    Country(name: 'Monténégro', flag: '🇲🇪', code: 'ME', dialCode: '+382'),
    Country(name: 'Mozambique', flag: '🇲🇿', code: 'MZ', dialCode: '+258'),
    Country(name: 'Namibie', flag: '🇳🇦', code: 'NA', dialCode: '+264'),
    Country(name: 'Nauru', flag: '🇳🇷', code: 'NR', dialCode: '+674'),
    Country(name: 'Népal', flag: '🇳🇵', code: 'NP', dialCode: '+977'),
    Country(name: 'Nicaragua', flag: '🇳🇮', code: 'NI', dialCode: '+505'),
    Country(name: 'Niger', flag: '🇳🇪', code: 'NE', dialCode: '+227'),
    Country(name: 'Nigéria', flag: '🇳🇬', code: 'NG', dialCode: '+234'),
    Country(name: 'Niue', flag: '🇳🇺', code: 'NU', dialCode: '+683'),
    Country(name: 'Norvège', flag: '🇳🇴', code: 'NO', dialCode: '+47'),
    Country(
      name: 'Nouvelle-Zélande',
      flag: '🇳🇿',
      code: 'NZ',
      dialCode: '+64',
    ),
    Country(name: 'Oman', flag: '🇴🇲', code: 'OM', dialCode: '+968'),
    Country(name: 'Ouganda', flag: '🇺🇬', code: 'UG', dialCode: '+256'),
    Country(name: 'Ouzbékistan', flag: '🇺🇿', code: 'UZ', dialCode: '+998'),
    Country(name: 'Pakistan', flag: '🇵🇰', code: 'PK', dialCode: '+92'),
    Country(name: 'Palaos', flag: '🇵🇼', code: 'PW', dialCode: '+680'),
    Country(name: 'Panama', flag: '🇵🇦', code: 'PA', dialCode: '+507'),
    Country(
      name: 'Papouasie-Nouvelle-Guinée',
      flag: '🇵🇬',
      code: 'PG',
      dialCode: '+675',
    ),
    Country(name: 'Paraguay', flag: '🇵🇾', code: 'PY', dialCode: '+595'),
    Country(name: 'Pays-Bas', flag: '🇳🇱', code: 'NL', dialCode: '+31'),
    Country(name: 'Pérou', flag: '🇵🇪', code: 'PE', dialCode: '+51'),
    Country(name: 'Philippines', flag: '🇵🇭', code: 'PH', dialCode: '+63'),
    Country(name: 'Pologne', flag: '🇵🇱', code: 'PL', dialCode: '+48'),
    Country(name: 'Portugal', flag: '🇵🇹', code: 'PT', dialCode: '+351'),
    Country(name: 'Qatar', flag: '🇶🇦', code: 'QA', dialCode: '+974'),
    Country(
      name: 'République centrafricaine',
      flag: '🇨🇫',
      code: 'CF',
      dialCode: '+236',
    ),
    Country(
      name: 'République démocratique du Congo',
      flag: '🇨🇩',
      code: 'CD',
      dialCode: '+243',
    ),
    Country(
      name: 'République dominicaine',
      flag: '🇩🇴',
      code: 'DO',
      dialCode: '+1',
    ),
    Country(
      name: 'République tchèque',
      flag: '🇨🇿',
      code: 'CZ',
      dialCode: '+420',
    ),
    Country(name: 'Roumanie', flag: '🇷🇴', code: 'RO', dialCode: '+40'),
    Country(name: 'Royaume-Uni', flag: '🇬🇧', code: 'GB', dialCode: '+44'),
    Country(name: 'Russie', flag: '🇷🇺', code: 'RU', dialCode: '+7'),
    Country(name: 'Rwanda', flag: '🇷🇼', code: 'RW', dialCode: '+250'),
    Country(
      name: 'Saint-Christophe-et-Niévès',
      flag: '🇰🇳',
      code: 'KN',
      dialCode: '+1',
    ),
    Country(name: 'Sainte-Lucie', flag: '🇱🇨', code: 'LC', dialCode: '+1'),
    Country(name: 'Saint-Marin', flag: '🇸🇲', code: 'SM', dialCode: '+378'),
    Country(
      name: 'Saint-Vincent-et-les-Grenadines',
      flag: '🇻🇨',
      code: 'VC',
      dialCode: '+1',
    ),
    Country(name: 'Salomon', flag: '🇸🇧', code: 'SB', dialCode: '+677'),
    Country(name: 'Salvador', flag: '🇸🇻', code: 'SV', dialCode: '+503'),
    Country(name: 'Samoa', flag: '🇼🇸', code: 'WS', dialCode: '+685'),
    Country(
      name: 'Sao Tomé-et-Principe',
      flag: '🇸🇹',
      code: 'ST',
      dialCode: '+239',
    ),
    Country(name: 'Sénégal', flag: '🇸🇳', code: 'SN', dialCode: '+221'),
    Country(name: 'Serbie', flag: '🇷🇸', code: 'RS', dialCode: '+381'),
    Country(name: 'Seychelles', flag: '🇸🇨', code: 'SC', dialCode: '+248'),
    Country(name: 'Sierra Leone', flag: '🇸🇱', code: 'SL', dialCode: '+232'),
    Country(name: 'Singapour', flag: '🇸🇬', code: 'SG', dialCode: '+65'),
    Country(name: 'Slovaquie', flag: '🇸🇰', code: 'SK', dialCode: '+421'),
    Country(name: 'Slovénie', flag: '🇸🇮', code: 'SI', dialCode: '+386'),
    Country(name: 'Somalie', flag: '🇸🇴', code: 'SO', dialCode: '+252'),
    Country(name: 'Soudan', flag: '🇸🇩', code: 'SD', dialCode: '+249'),
    Country(name: 'Soudan du Sud', flag: '🇸🇸', code: 'SS', dialCode: '+211'),
    Country(name: 'Sri Lanka', flag: '🇱🇰', code: 'LK', dialCode: '+94'),
    Country(name: 'Suède', flag: '🇸🇪', code: 'SE', dialCode: '+46'),
    Country(name: 'Suisse', flag: '🇨🇭', code: 'CH', dialCode: '+41'),
    Country(name: 'Suriname', flag: '🇸🇷', code: 'SR', dialCode: '+597'),
    Country(name: 'Syrie', flag: '🇸🇾', code: 'SY', dialCode: '+963'),
    Country(name: 'Tadjikistan', flag: '🇹🇯', code: 'TJ', dialCode: '+992'),
    Country(name: 'Taïwan', flag: '🇹🇼', code: 'TW', dialCode: '+886'),
    Country(name: 'Tanzanie', flag: '🇹🇿', code: 'TZ', dialCode: '+255'),
    Country(name: 'Tchad', flag: '🇹🇩', code: 'TD', dialCode: '+235'),
    Country(name: 'Thaïlande', flag: '🇹🇭', code: 'TH', dialCode: '+66'),
    Country(name: 'Timor oriental', flag: '🇹🇱', code: 'TL', dialCode: '+670'),
    Country(name: 'Togo', flag: '🇹🇬', code: 'TG', dialCode: '+228'),
    Country(name: 'Tonga', flag: '🇹🇴', code: 'TO', dialCode: '+676'),
    Country(
      name: 'Trinité-et-Tobago',
      flag: '🇹🇹',
      code: 'TT',
      dialCode: '+1',
    ),
    Country(name: 'Tunisie', flag: '🇹🇳', code: 'TN', dialCode: '+216'),
    Country(name: 'Turkménistan', flag: '🇹🇲', code: 'TM', dialCode: '+993'),
    Country(name: 'Turquie', flag: '🇹🇷', code: 'TR', dialCode: '+90'),
    Country(name: 'Tuvalu', flag: '🇹🇻', code: 'TV', dialCode: '+688'),
    Country(name: 'Ukraine', flag: '🇺🇦', code: 'UA', dialCode: '+380'),
    Country(name: 'Uruguay', flag: '🇺🇾', code: 'UY', dialCode: '+598'),
    Country(name: 'Vanuatu', flag: '🇻🇺', code: 'VU', dialCode: '+678'),
    Country(name: 'Vatican', flag: '🇻🇦', code: 'VA', dialCode: '+39'),
    Country(name: 'Venezuela', flag: '🇻🇪', code: 'VE', dialCode: '+58'),
    Country(name: 'Viêt Nam', flag: '🇻🇳', code: 'VN', dialCode: '+84'),
    Country(name: 'Yémen', flag: '🇾🇪', code: 'YE', dialCode: '+967'),
    Country(name: 'Zambie', flag: '🇿🇲', code: 'ZM', dialCode: '+260'),
    Country(name: 'Zimbabwe', flag: '🇿🇼', code: 'ZW', dialCode: '+263'),
    Country(name: 'Allemagne', flag: '🇩🇪', code: 'DE', dialCode: '+49'),
  ];

  Country _selectedCountry = const Country(
    name: 'France',
    flag: '🇫🇷',
    code: 'FR',
    dialCode: '+33',
  );

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _nextStep(LoginStep newStep) {
    _animationController.reset();
    setState(() => _step = newStep);
    _animationController.forward();
  }

  void _showCountryPicker() {
    List<Country> localFilteredCountries = List.from(_countries);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            void filterCountries(String query) {
              setState(() {
                if (query.isEmpty) {
                  localFilteredCountries = List.from(_countries);
                } else {
                  localFilteredCountries = _countries
                      .where(
                        (country) =>
                            country.name.toLowerCase().startsWith(
                              query.toLowerCase(),
                            ) ||
                            country.dialCode.contains(query),
                      )
                      .toList();
                }
              });
            }

            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Barre de titre
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Choisissez un pays',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Champ de recherche
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: 'Rechercher un pays...',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (value) {
                              filterCountries(value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Liste des pays
                  Expanded(
                    child: ListView.builder(
                      itemCount: localFilteredCountries.length,
                      itemBuilder: (context, index) {
                        final country = localFilteredCountries[index];
                        final isSelected =
                            country.code == _selectedCountry.code;

                        return ListTile(
                          leading: Text(
                            country.flag,
                            style: const TextStyle(fontSize: 24),
                          ),
                          title: Text(
                            country.name,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected
                                  ? const Color(0xFF25D366)
                                  : Colors.black,
                            ),
                          ),
                          trailing: Text(
                            country.dialCode,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? const Color(0xFF25D366)
                                  : Colors.grey,
                            ),
                          ),
                          selected: isSelected,
                          onTap: () {
                            this.setState(() => _selectedCountry = country);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Connexion',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: _buildStep(auth),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(AuthService auth) {
    switch (_step) {
      case LoginStep.phone:
        return _buildPhoneStep(auth);
      case LoginStep.otp:
        return _buildOtpStep(auth);
      case LoginStep.profile:
        return _buildProfileStep(auth);
    }
  }

  Widget _buildPhoneStep(AuthService auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        // Logo WhatsApp-like
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF25D366), // Couleur verte WhatsApp
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.chat, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 40),
        const Text(
          'Entrez votre numéro de téléphone',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          'WhatsApp a besoin de vérifier votre numéro de téléphone.',
          style: TextStyle(fontSize: 14, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        // Sélecteur de pays
        GestureDetector(
          onTap: _showCountryPicker,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Text(
                  _selectedCountry.flag,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  _selectedCountry.dialCode,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Container(width: 1, height: 20, color: Colors.grey.shade300),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _selectedCountry.name,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Champ numéro de téléphone
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text(
                _selectedCountry.dialCode,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Container(width: 1, height: 20, color: Colors.grey.shade300),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: 'numéro de téléphone',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Carrier charges may apply',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () async {
              if (_phoneController.text.isNotEmpty) {
                try {
                  final fullPhoneNumber =
                      '${_selectedCountry.dialCode}${_phoneController.text}';
                  final otpData = await auth.sendOTP(fullPhoneNumber);
                  setState(() {
                    _qrUrl = otpData['qr_url'];
                  });
                  _nextStep(LoginStep.otp);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: const Text(
              'Suivant',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildOtpStep(AuthService auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        // Logo WhatsApp-like
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF25D366), // Couleur verte WhatsApp
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.chat, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 40),
        const Text(
          'Scannez le QR code',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          'Ouvrez Google Authenticator et scannez ce QR code',
          style: TextStyle(fontSize: 14, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        // QR Code
        if (_qrUrl != null)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: QrImageView(
              data: _qrUrl!,
              version: QrVersions.auto,
              size: 200.0,
            ),
          ),
        const SizedBox(height: 20),
        // OTP Input Field (single field instead of 6 separate fields)
        SizedBox(
          width: 200,
          child: TextField(
            controller: _otpController,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              hintText: 'Entrez le code 6 chiffres',
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Vous n\'avez pas reçu le code ?',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        TextButton(
          onPressed: () async {
            try {
              final fullPhoneNumber =
                  '${_selectedCountry.dialCode}${_phoneController.text}';
              await auth.sendOTP(fullPhoneNumber);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Code renvoyé'),
                    backgroundColor: Color(0xFF25D366),
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          child: const Text(
            'Renvoyer le code',
            style: TextStyle(
              color: Color(0xFF25D366),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () async {
              // Collect OTP from individual fields
              String otp = '';
              // For now, use the main controller
              otp = _otpController.text;

              if (otp.length == 6) {
                try {
                  final fullPhoneNumber =
                      '${_selectedCountry.dialCode}${_phoneController.text}';
                  await auth.verifyOTP(fullPhoneNumber, otp);
                } catch (e) {
                  if (e.toString().contains('User not registered')) {
                    _nextStep(LoginStep.profile);
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: const Text(
              'Vérifier',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildProfileStep(AuthService auth) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          // Header avec gradient
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF25D366).withValues(alpha: 0.1),
                  const Color(0xFF25D366).withValues(alpha: 0.05),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                // Avatar avec possibilité d'upload
                Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF25D366),
                            const Color(0xFF128C7E),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF25D366,
                            ).withValues(alpha: 0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF25D366),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Créez votre profil',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Renseignez vos informations pour commencer',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // Formulaire avec design moderne
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                // Champ Prénom
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Prénom',
                      labelStyle: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      hintText: 'Entrez votre prénom',
                      prefixIcon: Icon(
                        Icons.person_outline,
                        color: const Color(0xFF25D366),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Champ Nom
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _surnameController,
                    decoration: InputDecoration(
                      labelText: 'Nom',
                      labelStyle: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      hintText: 'Entrez votre nom',
                      prefixIcon: Icon(
                        Icons.person,
                        color: const Color(0xFF25D366),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Champ Statut (optionnel)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _statusController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Statut (optionnel)',
                      labelStyle: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      hintText: 'Ex: "Disponible pour discuter"',
                      prefixIcon: Icon(
                        Icons.info_outline,
                        color: const Color(0xFF25D366),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Bouton Terminer avec design moderne
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF25D366),
                        const Color(0xFF128C7E),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF25D366).withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_nameController.text.isNotEmpty &&
                          _surnameController.text.isNotEmpty) {
                        try {
                          final fullPhoneNumber =
                              '${_selectedCountry.dialCode}${_phoneController.text}';
                          final profile = UserProfile(
                            id: 0,
                            name: _nameController.text,
                            surname: _surnameController.text,
                            phone: fullPhoneNumber,
                            photoUrl: '',
                            birthDate: DateTime.now(),
                            cell: '',
                            address: '',
                            status: _statusController.text,
                          );
                          await auth.register(profile);
                          await auth.verifyOTP(
                            fullPhoneNumber,
                            _otpController.text,
                          );
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          }
                        }
                      } else {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Veuillez remplir tous les champs obligatoires',
                              ),
                              backgroundColor: Colors.orange,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: const Text(
                      'Créer mon compte',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Texte d'information
                Text(
                  'En continuant, vous acceptez nos conditions d\'utilisation',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
