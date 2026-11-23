class Post {
  final String username;
  final String caption;
  final String imageUrl;

  const Post({
    required this.username,
    required this.caption,
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'caption': caption,
        'imageUrl': imageUrl,
      };

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      username: (json['username'] ?? '') as String,
      caption: (json['caption'] ?? '') as String,
      imageUrl: (json['imageUrl'] ?? '') as String,
    );
  }
}