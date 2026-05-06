import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  // Design system colors
  final Color _creamBg = const Color(0xFFFDF6F0);
  final Color _darkGreen = const Color(0xFF1B3A2D);
  final Color _accentGreen = const Color(0xFF2C5F2D);
  final Color _gold = const Color(0xFFD4A017);
  final Color _brownText = const Color(0xFF5C4033);
  final Color _lightGreen = const Color(0xFFB8E0D2);

  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Pest Control',
    'Harvest',
    'Market Price',
    'Feni',
    'Water',
  ];

  // Seed data for forum posts
  final List<_ForumPost> _posts = [
    _ForumPost(
      id: 1,
      author: 'Suresh',
      taluka: 'Ponda',
      isHot: true,
      category: 'Market Price',
      title: 'Rising cashew nut prices in Bicholim market today',
      body: 'Local traders offering \u20b9120/kg. Anyone seeing better rates near Panaji or Ponda?',
      likes: 42,
      comments: 15,
      timeAgo: '2h ago',
    ),
    _ForumPost(
      id: 2,
      author: 'Anjali',
      taluka: 'Mapusa',
      isHot: false,
      category: 'Pest Control',
      title: 'White spots on underside of cashew leaves',
      body: 'Could this be tea mosquito bug? Using organic neem spray currently.',
      likes: 12,
      comments: 8,
      timeAgo: '4h ago',
    ),
    _ForumPost(
      id: 3,
      author: 'Raul',
      taluka: 'Quepem',
      isHot: true,
      category: 'Feni',
      title: 'Started first batch of juice extraction!',
      body: 'Sugar content this year is exceptional. Looking forward to a great distillation season.',
      likes: 89,
      comments: 24,
      timeAgo: '6h ago',
    ),
    _ForumPost(
      id: 4,
      author: 'Manoj',
      taluka: 'Keri',
      isHot: false,
      category: 'Harvest',
      title: 'Need seasonal labour teams for Monday collection',
      body: 'Regular group from Karnataka is delayed. Need 5 people urgently.',
      likes: 5,
      comments: 2,
      timeAgo: '8h ago',
    ),
    _ForumPost(
      id: 5,
      author: 'Priya',
      taluka: 'Canacona',
      isHot: false,
      category: 'Pest Control',
      title: 'Sulphur spray worked for powdery mildew',
      body: 'Applied last week and seeing great results. Flowering looks much healthier now!',
      likes: 34,
      comments: 6,
      timeAgo: '12h ago',
    ),
    _ForumPost(
      id: 6,
      author: 'Rajan',
      taluka: 'Verna',
      isHot: false,
      category: 'Market Price',
      title: 'Best time to sell cashew nuts this season?',
      body: 'Prices fluctuating a lot. Should we wait or sell now before monsoon?',
      likes: 18,
      comments: 11,
      timeAgo: '1d ago',
    ),
  ];

  List<_ForumPost> get _filteredPosts {
    if (_selectedCategory == 'All') return _posts;
    return _posts.where((p) => p.category == _selectedCategory).toList();
  }

  void _toggleLike(int postId) {
    setState(() {
      final index = _posts.indexWhere((p) => p.id == postId);
      if (index != -1) {
        _posts[index].isLiked = !_posts[index].isLiked;
        _posts[index].likes += _posts[index].isLiked ? 1 : -1;
      }
    });
  }

  void _showComposeSheet() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    String selectedCategory = 'Pest Control';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _creamBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'New Post',
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _darkGreen,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                style: GoogleFonts.manrope(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Post title',
                  hintStyle: GoogleFonts.manrope(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                style: GoogleFonts.manrope(fontSize: 14),
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Share your experience or question...',
                  hintStyle: GoogleFonts.manrope(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedCategory,
                    isExpanded: true,
                    style: GoogleFonts.manrope(fontSize: 14, color: _brownText),
                    items: _categories
                        .where((c) => c != 'All')
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setSheetState(() => selectedCategory = v!),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Post shared with farmers!',
                          style: GoogleFonts.manrope(),
                        ),
                        backgroundColor: _accentGreen,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _darkGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Post',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _creamBg,
      appBar: AppBar(
        backgroundColor: _darkGreen,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Community Forum',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              'Connect with farmers across Goa',
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter chips
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        cat,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : _darkGreen,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                      backgroundColor: Colors.white,
                      selectedColor: _darkGreen,
                      side: BorderSide(
                        color: isSelected ? _darkGreen : Colors.grey[300]!,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      showCheckmark: false,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Posts list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredPosts.length,
              itemBuilder: (context, index) {
                final post = _filteredPosts[index];
                return _PostCard(
                  post: post,
                  darkGreen: _darkGreen,
                  accentGreen: _accentGreen,
                  gold: _gold,
                  brownText: _brownText,
                  lightGreen: _lightGreen,
                  onLike: () => _toggleLike(post.id),
                ).animate(delay: Duration(milliseconds: index * 50))
                    .slideY(begin: 0.1, end: 0, duration: 300.ms)
                    .fadeIn(duration: 200.ms);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showComposeSheet,
        backgroundColor: _darkGreen,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}

class _ForumPost {
  final int id;
  final String author;
  final String taluka;
  final bool isHot;
  final String category;
  final String title;
  final String body;
  int likes;
  final int comments;
  final String timeAgo;
  bool isLiked;

  _ForumPost({
    required this.id,
    required this.author,
    required this.taluka,
    required this.isHot,
    required this.category,
    required this.title,
    required this.body,
    required this.likes,
    required this.comments,
    required this.timeAgo,
    this.isLiked = false,
  });
}

class _PostCard extends StatelessWidget {
  final _ForumPost post;
  final Color darkGreen;
  final Color accentGreen;
  final Color gold;
  final Color brownText;
  final Color lightGreen;
  final VoidCallback onLike;

  const _PostCard({
    required this.post,
    required this.darkGreen,
    required this.accentGreen,
    required this.gold,
    required this.brownText,
    required this.lightGreen,
    required this.onLike,
  });

  Color _getCategoryColor() {
    switch (post.category) {
      case 'Pest Control':
        return const Color(0xFFE57373);
      case 'Harvest':
        return const Color(0xFF81C784);
      case 'Market Price':
        return const Color(0xFF64B5F6);
      case 'Feni':
        return const Color(0xFFFFB74D);
      case 'Water':
        return const Color(0xFF4DD0E1);
      default:
        return accentGreen;
    }
  }

  Color _getAvatarColor() {
    final colors = [
      const Color(0xFFE57373),
      const Color(0xFF81C784),
      const Color(0xFF64B5F6),
      const Color(0xFFFFB74D),
      const Color(0xFFBA68C8),
      const Color(0xFF4DD0E1),
    ];
    return colors[post.id % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              // Avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getAvatarColor(),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    post.author[0].toUpperCase(),
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Author info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${post.author} \u2022 ${post.taluka}',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: darkGreen,
                      ),
                    ),
                    Text(
                      post.timeAgo,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              // HOT badge
              if (post.isHot)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: gold,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('\u{1F525}', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 2),
                      Text(
                        'HOT',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Category badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _getCategoryColor().withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              post.category,
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _getCategoryColor().withOpacity(0.9),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Title
          Text(
            post.title,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 6),
          // Body
          Text(
            post.body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: brownText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          // Action row
          Row(
            children: [
              // Like button
              GestureDetector(
                onTap: onLike,
                child: Row(
                  children: [
                    Icon(
                      post.isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                      size: 18,
                      color: post.isLiked ? accentGreen : Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${post.likes}',
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: post.isLiked ? accentGreen : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              // Comments
              Row(
                children: [
                  Icon(Icons.chat_bubble_outline, size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${post.comments}',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Share
              Icon(Icons.share_outlined, size: 18, color: Colors.grey[600]),
            ],
          ),
        ],
      ),
    );
  }
}
