import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/country.dart';
import '../services/country_service.dart';

class CountryDetailScreen extends StatefulWidget {
  const CountryDetailScreen({super.key});

  @override
  State<CountryDetailScreen> createState() => _CountryDetailScreenState();
}

class _CountryDetailScreenState extends State<CountryDetailScreen> {
  final _controller = TextEditingController(text: 'Pakistan');
  final _service = CountryService();

  Country? _country;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _service.fetchByName(query);
      setState(() {
        _country = result;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _country = null;
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _buildHeaderImages(Country c) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _NetworkImageTile(
            title: 'Flag',
            url: c.flagPng,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Country Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: const InputDecoration(
                      hintText: 'Search country (e.g., Pakistan)',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _search,
                    icon: const Icon(Icons.search),
                    label: const Text('Search'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading) const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Expanded(
              child: _error != null
                  ? Center(child: Text(_error!, textAlign: TextAlign.center))
                  : _country == null
                      ? Center(
                          child: Text(
                            'Enter a country name and tap Search',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        )
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHeaderImages(_country!),
                              const SizedBox(height: 16),
                              Card(
                                elevation: 1,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _InfoRow(
                                          label: 'Common Name',
                                          value: _country!.commonName),
                                      _InfoRow(
                                          label: 'Official Name',
                                          value: _country!.officialName),
                                      _InfoRow(
                                          label: 'IOC Code',
                                          value: _country!.cioc),
                                      _InfoRow(
                                          label: 'Region',
                                          value: _country!.region),
                                      _InfoRow(
                                          label: 'Currency Symbol',
                                          value: _country!.currencySymbol),
                                      _InfoRow(
                                          label: 'Currency Name',
                                          value: _country!.currencyName),
                                      _InfoRow(
                                          label: 'Capital',
                                          value: _country!.capital),
                                      _InfoRow(
                                        label: 'Population',
                                        value: _country!.population?.toString(),
                                      ),
                                      _InfoRow(
                                        label: 'Languages',
                                        value: _country!.languages.isEmpty
                                            ? '—'
                                            : _country!.languages.join(', '),
                                      ),
                                      _InfoRow(
                                        label: 'Borders',
                                        value: _country!.borders.isEmpty
                                            ? '—'
                                            : _country!.borders.join(', '),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String? value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final text = value == null || value!.isEmpty ? '—' : value!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 140,
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _NetworkImageTile extends StatelessWidget {
  final String title;
  final String? url;
  const _NetworkImageTile({required this.title, required this.url});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 16 / 10,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: url == null || url!.isEmpty
                ? Container(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const Center(child: Text('No image')),
                  )
                : CachedNetworkImage(
                    imageUrl: url!,
                    fit: BoxFit.cover,
                    placeholder: (context, _) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, _, __) => Container(
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Center(child: Text('Failed to load')),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
