import 'package:flutter/material.dart';

class HampersCard extends StatelessWidget {
  final String image;
  final String name;
  final String store;
  final String description;
  final String price;

  const HampersCard({
    super.key,
    required this.image,
    required this.name,
    required this.store,
    required this.description,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 169,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 1.32,
                  child: image.isEmpty
                      ? Container(
                          color: const Color(0xFFF3EEE9),
                          child: const Icon(
                            Icons.image_outlined,
                            color: Color(0xFFB7ADA5),
                            size: 35,
                          ),
                        )
                      : Image(
                          image:
                              image.startsWith('http://') ||
                                  image.startsWith('https://')
                              ? NetworkImage(image)
                              : AssetImage(image) as ImageProvider,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFF3EEE9),
                              child: const Icon(
                                Icons.image_outlined,
                                color: Color(0xFFB7ADA5),
                                size: 35,
                              ),
                            );
                          },
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      store,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: Color(0xFF9B918A),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: Color(0xFF766E68),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF352B25),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
