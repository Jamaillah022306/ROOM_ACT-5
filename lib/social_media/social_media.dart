import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_colors.dart';
import '../demo_auth.dart';
import 'create_post_sheet.dart';
import 'post.dart';
import 'post_card.dart';

class SocialMediaPage extends StatefulWidget {
  final String username;

  const SocialMediaPage({
    super.key,
    required this.username,
  });

  @override
  State<SocialMediaPage> createState() => _SocialMediaPageState();
}

class _SocialMediaPageState extends State<SocialMediaPage> {
  final ScrollController scrollController = ScrollController();

  final List<Post> posts = [
    const Post(
      username: 'maria.santos',
      caption: 'Beach day with good vibes only 🌊☀️',
      imageUrl: 'https://picsum.photos/id/14/600/600',
    ),
    const Post(
      username: 'carlo.reyes',
      caption: 'Chasing sunsets in the mountains 🏔️',
      imageUrl: 'https://picsum.photos/id/29/600/600',
    ),
  ];

  // Sample stories (pwede nimo usbon ang mga ngalan)
  final List<String> stories = const [
    'maria.santos',
    'carlo.reyes',
    'jenny.cruz',
    'paolo.dela',
    'ana.lim',
    'mark.tan',
    'lea.gomez',
  ];

  static const String _storageKey = 'social_media_posts';

  // Display name (Jamaillah kung admin) ug ang initial niini
  String get displayName => DemoAuth.displayNameFor(widget.username);

  String get initial =>
      displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  // I-load ang na-save nga posts
  Future<void> loadPosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(_storageKey);

      if (saved == null) {
        return;
      }

      final List<dynamic> decoded = jsonDecode(saved) as List<dynamic>;
      final List<Post> loaded = decoded
          .map((e) => Post.fromJson(e as Map<String, dynamic>))
          .toList();

      if (!mounted) {
        return;
      }

      setState(() {
        posts
          ..clear()
          ..addAll(loaded);
      });
    } catch (_) {
      // Kung naay problema sa pag-load, gamiton lang ang default posts
    }
  }

  // I-save ang tanang posts
  Future<void> savePosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded =
          jsonEncode(posts.map((p) => p.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (_) {
      // dili i-crash ang app kung dili ma-save
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Future<void> openCreatePostSheet() async {
    final Post? newPost = await showModalBottomSheet<Post>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return CreatePostSheet(
          username: widget.username,
        );
      },
    );

    if (!mounted || newPost == null) {
      return;
    }

    setState(() {
      posts.insert(0, newPost);
    });

    savePosts();
  }

  void showComingSoon(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label is coming soon'),
        backgroundColor: AppColors.maroon,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // ---------- STORIES ----------

  Widget buildYourStory() {
    final Color bg = Theme.of(context).scaffoldBackgroundColor;

    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Column(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: CircleAvatar(
                    radius: 33,
                    backgroundColor: Colors.green,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.maroon,
                      shape: BoxShape.circle,
                      border: Border.all(color: bg, width: 2),
                    ),
                    child:
                        const Icon(Icons.add, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const SizedBox(
            width: 76,
            child: Text(
              'Your story',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStory(String name) {
    final String storyInitial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final Color fill =
        Colors.primaries[name.hashCode.abs() % Colors.primaries.length];
    final Color bg = Theme.of(context).scaffoldBackgroundColor;

    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  Color(0xFFFEDA75),
                  Color(0xFFFA7E1E),
                  Color(0xFFD62976),
                  Color(0xFF962FBF),
                ],
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bg,
              ),
              child: CircleAvatar(
                backgroundColor: fill,
                child: Text(
                  storyInitial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 76,
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStoriesRow() {
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        children: [
          buildYourStory(),
          ...stories.map(buildStory),
        ],
      ),
    );
  }

  // ---------- BOTTOM BAR ----------

  Widget buildBottomBar() {
    final Color iconColor = Colors.grey.shade800;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Home (selected, naay pill)
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () {
                  if (scrollController.hasClients) {
                    scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                },
                child: Container(
                  width: 72,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.maroon.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Icon(Icons.home_filled,
                      color: AppColors.maroon, size: 28),
                ),
              ),
              // Reels
              IconButton(
                onPressed: () => showComingSoon('Reels'),
                icon: Icon(Icons.smart_display_outlined,
                    color: iconColor, size: 28),
              ),
              // Messages (naay red dot)
              IconButton(
                onPressed: () => showComingSoon('Messages'),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(Icons.send_outlined, color: iconColor, size: 28),
                    Positioned(
                      right: -3,
                      bottom: -1,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Search
              IconButton(
                onPressed: () => showComingSoon('Search'),
                icon: Icon(Icons.search, color: iconColor, size: 30),
              ),
              // Profile
              IconButton(
                onPressed: () => showComingSoon('Profile'),
                icon: CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.green,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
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
      appBar: AppBar(
        title: const Text('Social Media'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.only(bottom: 90),
            itemCount: posts.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return buildStoriesRow();
              }

              final post = posts[index - 1];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: PostCard(
                  key: ObjectKey(post),
                  post: post,
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: buildBottomBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: openCreatePostSheet,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        tooltip: 'Create Post',
        child: const Icon(Icons.add),
      ),
    );
  }
}