import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/product_details_model.dart';
import '../provider/product_provider.dart';
import '../widgets/error_state.dart';
import '../widgets/offline_banner.dart';

class ProductDetailsScreen extends StatefulWidget {
  final int productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProductDetails(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text('Product Details'),
          backgroundColor: Colors.green,
          elevation: 0,
        ),
        body: Consumer<ProductProvider>(
          builder: (context, provider, child) {
            if (provider.isDetailsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.detailsErrorMessage != null) {
              return ErrorStateWidget(
                message: provider.detailsErrorMessage!,
                onRetry: () {
                  context.read<ProductProvider>().fetchProductDetails(
                    widget.productId,
                  );
                },
              );
            }

            final product = provider.selectedProduct;

            if (product == null) {
              return const Center(child: Text('Product details not available'));
            }

            return _buildProductDetails(product, provider.isDetailsFromCache);
          },
        ),
      ),
    );
  }

  Widget _buildProductDetails(ProductDetailsModel product, bool isFromCache) {
    final images = product.images ?? [];

    final originalPrice = product.price ?? 0;
    final discount = product.discountPercentage ?? 0;

    final discountedPrice = originalPrice - (originalPrice * discount / 100);

    final rating = (product.rating ?? 0).clamp(0, 5);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isFromCache) const OfflineBanner(),
          // Product image gallery
          _buildImageGallery(images, product.thumbnail),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category and availability
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildChip(
                      product.category ?? 'Uncategorized',
                      Colors.blue,
                    ),
                    _buildChip(
                      product.availabilityStatus ?? 'Unknown',
                      Colors.green,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Product title
                Text(
                  product.title ?? 'Product',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                // Brand
                Text(
                  'Brand: ${product.brand ?? 'N/A'}',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          size: 20,
                          color: Colors.amber,
                        );
                      }),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      (product.rating ?? 0).toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '(${product.reviews?.length ?? 0} reviews)',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Price
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '\$${discountedPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (discount > 0) ...[
                      Text(
                        '\$${originalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade500,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildChip(
                        '${discount.toStringAsFixed(1)}% OFF',
                        Colors.red,
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 20),

                const Divider(),

                // Description
                _buildSectionTitle('Description'),

                const SizedBox(height: 12),

                Text(
                  product.description ?? 'No description available.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Colors.grey.shade700,
                  ),
                ),

                const SizedBox(height: 20),

                const Divider(),
                const SizedBox(height: 20),
                // Product information
                _buildSectionTitle('Product Information'),

                const SizedBox(height: 12),

                _buildInfoRow('Category', product.category ?? 'N/A'),
                _buildInfoRow('Brand', product.brand ?? 'N/A'),
                _buildInfoRow('SKU', product.sku ?? 'N/A'),
                _buildInfoRow('Stock', '${product.stock ?? 0}'),
                _buildInfoRow('Weight', '${product.weight ?? 0}'),
                _buildInfoRow(
                  'Availability',
                  product.availabilityStatus ?? 'N/A',
                ),
                _buildInfoRow('Warranty', product.warrantyInformation ?? 'N/A'),
                _buildInfoRow('Shipping', product.shippingInformation ?? 'N/A'),
                _buildInfoRow('Return Policy', product.returnPolicy ?? 'N/A'),
                _buildInfoRow(
                  'Minimum Order',
                  '${product.minimumOrderQuantity ?? 0}',
                ),

                const Divider(),
                const SizedBox(height: 20),

                // Dimensions
                if (product.dimensions != null) ...[
                  _buildSectionTitle('Dimensions'),
                  _buildInfoRow('Width', '${product.dimensions!.width ?? 0}'),
                  _buildInfoRow('Height', '${product.dimensions!.height ?? 0}'),
                  _buildInfoRow('Depth', '${product.dimensions!.depth ?? 0}'),
                ],

                // Tags
                if (product.tags?.isNotEmpty == true) ...[
                  const SizedBox(height: 16),
                  _buildSectionTitle('Tags'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: product.tags!.map((tag) {
                      return _buildChip(tag, Colors.blueGrey);
                    }).toList(),
                  ),
                ],

                // Customer reviews
                if (product.reviews?.isNotEmpty == true) ...[
                  const SizedBox(height: 20),
                  const Divider(),
                  _buildSectionTitle('Customer Reviews'),
                  const SizedBox(height: 12),

                  ...product.reviews!.map((review) => _buildReviewCard(review)),
                ],

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Product image gallery
  Widget _buildImageGallery(List<String> images, String? thumbnail) {
    final galleryImages = images.isNotEmpty
        ? images
        : (thumbnail != null && thumbnail.isNotEmpty
              ? [thumbnail]
              : <String>[]);

    if (galleryImages.isEmpty) {
      return Container(
        height: 280,
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 60,
            color: Colors.grey,
          ),
        ),
      );
    }

    return SizedBox(
      height: 280,
      child: PageView.builder(
        itemCount: galleryImages.length,
        itemBuilder: (context, index) {
          return Image.network(
            galleryImages[index],
            width: double.infinity,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 50,
                  color: Colors.grey,
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Section title
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  // Information row
  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // Information chip
  Widget _buildChip(String title, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildReviewCard(Review review) {
    final rating = (review.rating ?? 0).clamp(0, 5);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.reviewerName ?? 'Customer',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),

              // Display stars based on rating
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    size: 16,
                    color: Colors.amber,
                  );
                }),
              ),

              // const SizedBox(width: 5),
              // Text('$rating'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.comment ?? '',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          if (review.date != null) ...[
            const SizedBox(height: 8),
            Text(
              '${review.date!.day}/${review.date!.month}/${review.date!.year}',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
        ],
      ),
    );
  }
}
