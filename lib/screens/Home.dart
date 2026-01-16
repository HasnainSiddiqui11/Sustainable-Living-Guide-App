import 'package:flutter/material.dart';
import 'top_header.dart'; // Assuming this file exists
import 'bottom_navbar.dart'; // Assuming this file exists
import 'side_nav.dart';


class AnimatedStat extends StatelessWidget {
  final IconData icon;
  final int endValue;
  final String label;

  const AnimatedStat({
    super.key,
    required this.icon,
    required this.endValue,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.green, size: 40),
        const SizedBox(height: 10),
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: endValue),
          duration: const Duration(seconds: 2),
          builder: (context, value, child) {
            return Text(
              '$value+',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
      ],
    );
  }
}


class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedPage = 'Home';
  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;
  


 return Scaffold(
    key: _scaffoldKey,
    drawer: SideNav(
      selected: _selectedPage,
      onItemSelected: (title) {
        setState(() {
          _selectedPage = title;
        });
        switch (title) {
          case 'Dashboard':
            Navigator.pushReplacementNamed(context, '/');
            break;
          case 'Carbon Tracker':
            Navigator.pushReplacementNamed(context, '/carbon_tracker_page');
             break;
          case 'Waste Tracker':
            Navigator.pushReplacementNamed(context, '/waste_tracker_page');
 break;
          case 'Eco-Lifestyle':
            Navigator.pushReplacementNamed(context, '/eco_lifestyle');
            break;
          case 'Sustainable Living':
            Navigator.pushReplacementNamed(context, '/sustainable_living_page');
            break;
             
                case 'Forum & Support':
              Navigator.pushReplacementNamed(context, '/support');
              break;
      
        }
      },
    ),
    body: Column(
      children: [
        TopHeader(
          onMenuPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeroSection(),
                  // Replaced existing _buildInfoCards with the new design
                  _buildInfoCards(isMobile),
                  
                  // Replaced _buildSmallStepsSection with the "We Provide Energy" section
                  _buildProvideEnergySection(isMobile),
                  _buildStatsSection(),
                  _buildRecentCausesSection(isMobile),
                  _buildWhatWeOfferSection(),
                  _buildTeamAndContactSection(isMobile),

                ],
              ),
            ),
          ),
        ],
      ),
    bottomNavigationBar: BottomNavbar(),
// bottomNavigationBar: isMobile ? BottomNavbar() : null,//only show on mob
// bottomNavigationBar: !isMobile ? BottomNavbar() : null,//  only shows it on wider screens

    );
  }

  // ===================== Widget Methods ========================

  Widget _buildDrawerItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () => Navigator.pop(context),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      height: 400,
      width: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/hero.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Taking Small Steps to Make Earth a Better Planet',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 36,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // UPDATED: _buildInfoCards to match the new design with 4 cards and hover effects
  Widget _buildInfoCards(bool isMobile) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      transform: Matrix4.translationValues(0.0, -80.0, 0.0),
      child: Wrap(
        spacing: 20,
        runSpacing: 20,
        alignment: WrapAlignment.center,
        children: [
          _buildHoverCard(context, "01.", "Recycling", Icons.recycling, Colors.green, isMobile),
          _buildHoverCard(context, "02.", "Save Forests", Icons.forest, Colors.black, isMobile),
          _buildHoverCard(context, "03.", "Eco System", Icons.eco, Colors.black, isMobile),
          _buildHoverCard(context, "04.", "Power Grow up", Icons.bolt, Colors.black, isMobile),
        ],
      ),
    );
  }

  // NEW: _buildHoverCard for the individual info cards
  Widget _buildHoverCard(BuildContext context, String number, String title, IconData icon, Color bgColor, bool isMobile) {
    final ValueNotifier<bool> _hoverNotifier = ValueNotifier(false);

    return MouseRegion(
      onEnter: (_) => _hoverNotifier.value = true,
      onExit: (_) => _hoverNotifier.value = false,
      child: GestureDetector(
        onTapDown: (_) => _hoverNotifier.value = true,
        onTapUp: (_) => _hoverNotifier.value = false,
        child: ValueListenableBuilder<bool>(
          valueListenable: _hoverNotifier,
          builder: (context, isHovered, child) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isMobile ? MediaQuery.of(context).size.width * 0.9 : 220,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isHovered ? 0.3 : 0.1), // More prominent shadow on hover
                    blurRadius: 10,
                    spreadRadius: isHovered ? 4 : 2, // More spread on hover
                    offset: Offset(0, isHovered ? 8 : 4), // Lift more on hover
                  )
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Align content to start
                children: [
                  // Background icon with zoom effect
                  Align(
                    alignment: Alignment.centerRight, // Align icon to the right based on image
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 200),
                      scale: isHovered ? 1.2 : 1.0,
                      child: Opacity( // Added opacity for subtle background icon
                        opacity: 0.1,
                        child: Icon(icon, size: 80, color: Colors.white), // Larger icon for background
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    number,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Lorem ipsum dolor sit amet, consectetur adipiscing elit",
                    textAlign: TextAlign.left, // Align text to left
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      // Text("SEE MORE", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                      // SizedBox(width: 4),
                      // Icon(Icons.arrow_forward, color: Colors.white70, size: 10),
                    ],
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // RENAMED and MODIFIED: _buildSmallStepsSection to _buildProvideEnergySection
 Widget _buildProvideEnergySection(bool isMobile) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
    child: isMobile
        ? const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "We Provide Energy GreenFinity A Solar Energy team",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 20),
              Text(
                "Mauris id enim id purus ornare tincidunt. Aenean vel consequat risus. Proin viverra nisi at nisl imperdiet auctor. Donec ornare, est sed tincidunt placerat, sem mi suscipit mi, at varius enim sem at sem. Fusce tempus ex nibh.",
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
            ],
          )
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: const Text(
                      "We Provide Energy GreenFinity A Solar Energy team",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                  Container(
                    width: 3,
                    height: 100,
                    color: Colors.green,
                    margin: const EdgeInsets.only(right: 30),
                  ),
                  Expanded(
                    flex: 2,
                    child: const Text(
                      "Mauris id enim id purus ornare tincidunt. Aenean vel consequat risus. Proin viverra nisi at nisl imperdiet auctor. Donec ornare, est sed tincidunt placerat, sem mi suscipit mi, at varius enim sem at sem. Fusce tempus ex nibh.",
                      style: TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
  );
}


  // The _buildInfoCard from your original code (no longer used in _buildInfoCards, but kept here if other parts use it)
  Widget _buildInfoCard(IconData icon, String title, String description, {required bool isHighlighted}) {
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: isHighlighted ? Colors.green : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 40, color: isHighlighted ? Colors.white : Colors.green),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isHighlighted ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isHighlighted ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // Original _buildSmallStepsSection - commented out as it's replaced by _buildProvideEnergySection
  /*
  Widget _buildSmallStepsSection(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSmallStepsImage(),
                const SizedBox(height: 30),
                _buildSmallStepsText(),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 500,
                  child: _buildSmallStepsImage(),
                ),
                const SizedBox(width: 60),
                Expanded(child: _buildSmallStepsText()),
              ],
            ),
    );
  }
  */

  // Original _buildSmallStepsImage - commented out as it's replaced by _buildProvideEnergySection
  /*
  Widget _buildSmallStepsImage() {
    return Stack(
      alignment: Alignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/images/children_planting.jpg',
            height: 350,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(18),
            child: const Icon(Icons.play_arrow, color: Colors.white, size: 40),
          ),
        ),
        Positioned(
          bottom: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Want to Watch How We Work',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
  */

  // Original _buildSmallStepsText - commented out as it's replaced by _buildProvideEnergySection
  /*
  Widget _buildSmallStepsText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'We are Taking Small Steps\nto Make Earth Better Planet',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 10),
        Container(height: 4, width: 60, color: Colors.green),
        const SizedBox(height: 20),
        const Text(
          'One of the serious issues faced by our modern world is environmental pollution, '
          'and it seems to be getting worse with each passing day. The land we live on, our '
          'day-to-day environment, and pollution has existed for centuries.',
          style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.6),
        ),
        const SizedBox(height: 20),
        _buildCheckListItem('Protect and enhance environment for future generations.'),
        _buildCheckListItem('Ecosystems are important to maintaining a healthy planet.'),
        _buildCheckListItem('Help protect the environment and combat its natural resources.'),
      ],
    );
  }
  */

  // Original _buildCheckListItem - commented out as it's replaced by _buildProvideEnergySection
  /*
  Widget _buildCheckListItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
  */
Widget _buildStatsSection() {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 24),
    decoration: BoxDecoration(
      color: Colors.black87,
      image: const DecorationImage(
        image: AssetImage('assets/images/solar_panels.jpg'),
        fit: BoxFit.cover,
        colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
      ),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceAround,
      runAlignment: WrapAlignment.center,
      spacing: 40,
      runSpacing: 40,
      children: const [
        AnimatedStat(icon: Icons.forest, endValue: 20403, label: 'Trees Saved'),
        AnimatedStat(icon: Icons.pets, endValue: 4695, label: 'Animals Saved'),
        AnimatedStat(icon: Icons.solar_power, endValue: 3235, label: 'Solar Installed'),
        AnimatedStat(icon: Icons.water_drop, endValue: 6452, label: 'Water Resources'),
      ],
    ),
  );
}


 // =======================================================================
  // >>>>> CORRECTED ECOLOGY DESIGN WIDGETS <<<<<
  // =======================================================================

 // This function now contains the new design
Widget _buildRecentCausesSection(bool isMobile) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 60),
    child: Center( // Make entire section center aligned
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildEcologyLeft(),
                const SizedBox(height: 40),
                _buildEcologyRight(),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center, // Center Row
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 1, child: _buildEcologyLeft()),
                const SizedBox(width: 60),
                Expanded(flex: 1, child: _buildEcologyRight()),
              ],
            ),
    ),
  );
}

// Corrected _buildEcologyLeft to use the right item design and structure
Widget _buildEcologyLeft() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center, // Vertically center in row
      children: [
        // Removed green line and title
        _buildLeftEcologyItem(
          Icons.pets,
          "Ecology Today",
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod",
        ),
        const SizedBox(height: 25),
        _buildLeftEcologyItem(
          Icons.recycling,
          "Environment Saving Technologies",
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod",
        ),
        const SizedBox(height: 25),
        _buildLeftEcologyItem(
          Icons.eco,
          "Plant Ecology",
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod",
        ),
      ],
    ),
  );
}



// Helper for the left side items
Widget _buildLeftEcologyItem(IconData icon, String title, String description) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 30),
      ),
      const SizedBox(width: 20),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 5),
            Text(
              description,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
      ),
    ],
  );
}

// Circular graphic
Widget _buildEcologyRight() {
  return Center(
    child: Container(
      width: 380,
      height: 380,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.green.shade200, width: 5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(
            child: Opacity(
              opacity: 0.08,
              // child: Image.asset(
              //   'assets/images/globe_subtle.png',
              //   width: double.infinity,
              //   height: double.infinity,
              //   fit: BoxFit.cover,
              //   colorBlendMode: BlendMode.modulate,
              //   color: Colors.lightGreen,
              // ),
            ),
          ),
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 5,
                ),
              ],
              image: const DecorationImage(
                image: AssetImage('assets/images/girl_holding_plant.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 0,
            child: _buildArcSegment(
              icon: Icons.savings,
              text: 'Save\nmoney',
              alignment: Alignment.centerRight,
            ),
          ),
          Positioned(
            top: 10,
            right: 0,
            child: _buildArcSegment(
              icon: Icons.home,
              text: 'Green\nHomes',
              alignment: Alignment.centerLeft,
            ),
          ),
          Positioned(
            bottom: 10,
            right: 0,
            child: _buildArcSegment(
              icon: Icons.emoji_objects_outlined,
              text: 'Give\nFuture',
              alignment: Alignment.centerLeft,
            ),
          ),
        ],
      ),
    ),
  );
}

// Arc segment for circular graphic
Widget _buildArcSegment({
  required IconData icon,
  required String text,
  required Alignment alignment,
}) {
  return Container(
    width: 150,
    height: 150,
    alignment: alignment,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.green, size: 35),
        const SizedBox(height: 5),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}

// CONTINUES WITH NEXT SECTION ↓↓↓

// What We Offer section
Widget _buildWhatWeOfferSection() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'What We Offer',
          style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212529)),
        ),
        const SizedBox(height: 15),
        Container(height: 4, width: 70, color: Colors.green),
        const SizedBox(height: 30),
        const SizedBox(
          width: 700,
          child: Text(
            'Mauris id enim id purus ornare tincidunt. Aenean vel consequat risus. Proin viverra nisi at nisl imperdiet auctor. Donec ornare, est sed tincidunt placerat.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
          ),
        ),
        const SizedBox(height: 50),
        Wrap(
          spacing: 30,
          runSpacing: 30,
          alignment: WrapAlignment.center,
          children: const [
            OfferCard(
              iconData: Icons.air,
              title: 'Wind Energy',
              description: 'Mauris id enim id purus ornare tincidunt.',
            ),
            OfferCard(
              iconData: Icons.energy_savings_leaf_outlined,
              title: 'Renewable Energy',
              description: 'Mauris id enim id purus ornare tincidunt.',
            ),
            OfferCard(
              iconData: Icons.directions_car_filled_outlined,
              title: 'Solar Energy',
              description: 'Mauris id enim id purus ornare tincidunt.',
            ),
            OfferCard(
              iconData: Icons.eco_outlined,
              title: 'Solar Energy',
              description: 'Mauris id enim id purus ornare tincidunt.',
            ),
            OfferCard(
              iconData: Icons.lightbulb_outline,
              title: 'Energy Saving',
              description: 'Mauris id enim id purus ornare tincidunt.',
            ),
            OfferCard(
              iconData: Icons.recycling_outlined,
              title: 'Green Technology',
              description: 'Mauris id enim id purus ornare tincidunt.',
            ),
          ],
        ),
      ],
    ),
  );
}



// =======================================================================
  // >>>>> REVISED TEAM AND CONTACT SECTION WIDGETS <<<<<
  // =======================================================================

  Widget _buildTeamAndContactSection(bool isMobile) {
    return Container(
      color: Colors.white, // Background color for the entire section
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Column(
        children: [
          // Team Section Heading
          const Text(
            'Our Team',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(height: 4, width: 60, color: Colors.green), // Green underline
          const SizedBox(height: 40),

          // Team Member Cards
          Wrap(
            spacing: 20, // Horizontal spacing between cards
            runSpacing: 20, // Vertical spacing between rows of cards
            alignment: WrapAlignment.center, // Center the cards
            children: [
              _buildTeamCard('assets/images/member1.png', 'Johnny', 'CEO'), //
              _buildTeamCard('assets/images/member2.png', 'Sophia Jones', 'Founder'), //
              _buildTeamCard('assets/images/member3.png', 'Jackson', 'Project Head'), //
              // _buildTeamCard('assets/images/member4.jpg', 'Peterson', 'CEO'), //
            ],
          ),
          const SizedBox(height: 60),

          // Contact Section (Responsive Layout)
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // Align info to start in mobile
                  children: [
                    // _buildContactInfo(),
                    const SizedBox(height: 40),
                    // _buildContactForm(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start, // Align info to start in desktop
                  children: [
                    // Expanded(child: _buildContactInfo()),
                    const SizedBox(width: 60),
                    // Expanded(child: _buildContactForm()),
                  ],
                ),
        ],
      ),
    );
  }

  // Helper for Team Member Cards (Revised)
  Widget _buildTeamCard(String imagePath, String name, String role) {
    return SizedBox( // Use SizedBox to control card width
      width: 180, // Card width as per design
      child: Column(
        children: [
          // Image with rounded corners and subtle shadow/border effect
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8), // Rounded corners for image
              child: Image.asset(
                imagePath,
                height: 160, // Image height
                width: 160, // Image width
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), // Name style
          const SizedBox(height: 4),
          Container(
            width: double.infinity, // Occupy full width
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8), // Adjusted vertical padding
            decoration: BoxDecoration(
              color: Colors.green, // Solid green background for role
              borderRadius: BorderRadius.circular(4), // Slightly rounded corners
            ),
            child: Text(
              role,
              textAlign: TextAlign.center, // Center role text
              style: const TextStyle(color: Colors.white, fontSize: 12), // White text for role
            ),
          ),
        ],
      ),
    );
  }

  // Helper for Contact Information (Revised)
  // Widget _buildContactInfo() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       const Text(
  //         "Want to talk? Let’s do it!", // Heading text
  //         style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
  //       ),
  //       const SizedBox(height: 10),
  //       Container(height: 4, width: 60, color: Colors.green), // Green underline for heading
  //       const SizedBox(height: 20),
  //       Row(
  //         children: const [
  //           Icon(Icons.location_on, color: Colors.green), // Location icon
  //           SizedBox(width: 10),
  //           Expanded(child: Text('7364 Riverwood Street, Suite 6574, Cottonwood')), // Address text
  //         ],
  //       ),
  //       const SizedBox(height: 10),
  //       Row(
  //         children: const [
  //           Icon(Icons.phone, color: Colors.green), // Phone icon
  //           SizedBox(width: 10),
  //           Text('+1(241)2867-63478'), // Phone number text
  //         ],
  //       ),
  //       const SizedBox(height: 10),
  //       Row(
  //         children: const [
  //           Icon(Icons.email, color: Colors.green), // Email icon
  //           SizedBox(width: 10),
  //           Text('Email: support@breno.com'), // Email text
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // // Helper for Contact Form (Revised)
  // Widget _buildContactForm() {
  //   return Container(
  //     padding: const EdgeInsets.all(24),
  //     decoration: BoxDecoration(
  //       color: Colors.green, // Solid green background for form
  //       borderRadius: BorderRadius.circular(12), // Rounded corners for form container
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Text(
  //           'Any Questions?', // Form heading text
  //           style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white), // White text
  //         ),
  //         const SizedBox(height: 20),
  //         _buildFormTextField('Your Name*'), //
  //         const SizedBox(height: 10),
  //         _buildFormTextField('Your Email*'), //
  //         const SizedBox(height: 10),
  //         _buildFormTextField('Message', maxLines: 3), //
  //         const SizedBox(height: 20),
  //         ElevatedButton(
  //           onPressed: () {},
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Colors.black, // Black button background
  //             foregroundColor: Colors.white, // White text on button
  //             padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15), // Adjusted vertical padding
  //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)), // Rounded button corners
  //             minimumSize: const Size(double.infinity, 50), // Make button full width
  //           ),
  //           child: const Text('Send'), // Button text
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // // Helper for Form Text Fields (Revised)
  // Widget _buildFormTextField(String hint, {int maxLines = 1}) {
  //   return TextField(
  //     maxLines: maxLines,
  //     decoration: InputDecoration(
  //       hintText: hint, // Hint text
  //       filled: true,
  //       fillColor: Colors.white, // White fill color
  //       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // Adjusted padding
  //       border: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(8), // Rounded corners for text field
  //         borderSide: BorderSide.none, // No border visible
  //       ),
  //       enabledBorder: OutlineInputBorder( // Ensure no border when enabled
  //         borderRadius: BorderRadius.circular(8),
  //         borderSide: BorderSide.none,
  //       ),
  //       focusedBorder: OutlineInputBorder( // No border when focused either, but could add a subtle green border if desired
  //         borderRadius: BorderRadius.circular(8),
  //         borderSide: BorderSide.none,
  //       ),
  //     ),
  //   );
  // }

}

// Naya Stateful Widget Hover Effect ke liye
class OfferCard extends StatefulWidget {
  final IconData iconData;
  final String title;
  final String description;

  const OfferCard({
    super.key,
    required this.iconData,
    required this.title,
    required this.description,
  });

  @override
  State<OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends State<OfferCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 360,
        height: 150,
        // Hover par card ko uthane ke liye transform
        transform: Matrix4.translationValues(0, _isHovered ? -8 : 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            // Hover par shadow ko gehra karne ke liye
            BoxShadow(
              color: _isHovered
                  ? Colors.black.withOpacity(0.15)
                  : Colors.black.withOpacity(0.05),
              spreadRadius: 4,
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        // ClipRRect taake corner tag border ke bahar na jaye
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            children: [
              // Card ka content
              Padding(
                padding: const EdgeInsets.all(25.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(widget.iconData,
                          color: Colors.green, size: 30),
                    ),
                    const SizedBox(width: 20),
                    // Text
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF212529),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.description,
                            style: const TextStyle(
                                color: Colors.black54, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Corner wala green tag
              Positioned(
                top: 0,
                right: 0,
                child: ClipPath(
                  clipper: _CornerClipper(),
                  child: Container(
                    width: 45,
                    height: 45,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom Clipper jo corner tag ka triangle shape banata hai
class _CornerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width, 0); // Top-right
    path.lineTo(0, 0);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}