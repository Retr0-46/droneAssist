// API Response Models 
 
class InstructionItem { 
  final int id; 
  final String title; 
  final String? qrCode; 
  final String barcode; 
  final String thumbnailUrl; 
  final List<String> tags; 
 
  InstructionItem({ 
    required this.id, 
    required this.title, 
    this.qrCode, 
    required this.barcode, 
    required this.thumbnailUrl, 
    required this.tags, 
  }); 
 
  factory InstructionItem.fromJson(Map<String, dynamic> json) { 
    return InstructionItem( 
      id: json['id'] as int, 
      title: json['title'] as String, 
      qrCode: json['qr_code'] as String?, 
      barcode: json['barcode'] as String, 
      thumbnailUrl: json['thumbnail_url'] as String, 
      tags: List<String>.from(json['tags'] ?? []), 
    ); 
  } 
 
  Map<String, dynamic> toJson() { 
    return { 
      'id': id, 
      'title': title, 
      'qr_code': qrCode, 
      'barcode': barcode, 
      'thumbnail_url': thumbnailUrl, 
      'tags': tags, 
    }; 
  } 
}
 
class InstructionsResponse { 
  final List<InstructionItem> items; 
  final int? nextCursor; 
  final bool hasMore; 
 
  InstructionsResponse({ 
    required this.items, 
    this.nextCursor, 
    required this.hasMore, 
  }); 
 
  factory InstructionsResponse.fromJson(Map<String, dynamic> json) { 
    return InstructionsResponse( 
      items: (json['items'] as List<dynamic>) 
          .map((item) => InstructionItem.fromJson(item as Map<String, dynamic>)) 
          .toList(), 
      nextCursor: json['next_cursor'] as int?, 
      hasMore: json['has_more'] as bool, 
    ); 
  } 
 
  Map<String, dynamic> toJson() { 
    return { 
      'items': items.map((item) => item.toJson()).toList(), 
      'next_cursor': nextCursor, 
      'has_more': hasMore, 
    }; 
  } 
}
