import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  int _selectedChipIndex = 0;
  final List<String> _chips = ["All", "Services", "General", "Account"];
  String _searchQuery = "";

  final List<String> _faqs = [
    "How do car parking apps work?",
    "Is there a Cancel Policy?",
    "What Payment methods parking app accepts",
    "What security measures are in place?",
    "How do i contact customer support?",
    "What if i encounter techical problems",
    "How to add reviews",
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: const CustomBackButton(),
          title: const Text(
            "Help Center",
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: Color(0xFF00392F),
            ),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(130),
            child: Column(
              children: [
                // Search Field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: "Search",
                        hintStyle: TextStyle(
                          fontFamily: 'Microgramma',
                          color: Colors.black45,
                        ),
                        prefixIcon: Icon(Icons.search, color: Colors.black45),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Tab Bar
                const TabBar(
                  indicatorColor: Color(0xFF00392F),
                  labelColor: Color(0xFF00392F),
                  unselectedLabelColor: Colors.black45,
                  labelStyle: TextStyle(
                    fontFamily: 'Microgramma',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontFamily: 'Microgramma',
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                  tabs: [
                    Tab(text: "FAQ"),
                    Tab(text: "Contact Us"),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildFaqTab(),
            _buildContactUsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqTab() {
    return Column(
      children: [
        const SizedBox(height: 16),
        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: List.generate(_chips.length, (index) {
              final isSelected = _selectedChipIndex == index;
              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: ChoiceChip(
                  label: Text(
                    _chips[index],
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      color: isSelected ? Colors.white : const Color(0xFF00392F),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedChipIndex = index;
                    });
                  },
                  backgroundColor: Colors.white,
                  selectedColor: const Color(0xFF00392F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? const Color(0xFF00392F) : const Color(0xFFE0E0E0),
                    ),
                  ),
                  showCheckmark: false,
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 16),
        // Accordion List
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            children: [
              ..._faqs
                  .where((faq) => faq.toLowerCase().contains(_searchQuery))
                  .map((faq) => _buildFaqItem(faq)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFaqItem(String question) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: Colors.black,
          collapsedIconColor: Colors.black,
          title: Text(
            question,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          children: const [
            Padding(
              padding: EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
              child: Text(
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed eu tempus ex. Sed felis mauris, lacinia a fermentum sed, volutpat at magna.",
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 13,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactUsTab() {
    final contacts = [
      {'icon': Icons.headset_mic_outlined, 'title': 'Customer Service'},
      {'icon': Icons.chat_bubble_outline, 'title': 'Whatsapp'},
      {'icon': Icons.language, 'title': 'Website'},
      {'icon': Icons.facebook, 'title': 'Facebook'},
      {'icon': Icons.camera_alt_outlined, 'title': 'Instagram'},
    ];

    final filtered = contacts.where((c) {
      return (c['title'] as String).toLowerCase().contains(_searchQuery);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20.0),
      children: filtered.map((c) => _buildContactItem(c['icon'] as IconData, c['title'] as String)).toList(),
    );
  }

  Widget _buildContactItem(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: Colors.black,
          collapsedIconColor: Colors.black,
          leading: Icon(icon, color: const Color(0xFF00392F)),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          children: const [
            Padding(
              padding: EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
              child: Text(
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed eu tempus ex. Sed felis mauris, lacinia a fermentum sed, volutpat at magna.",
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 13,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
