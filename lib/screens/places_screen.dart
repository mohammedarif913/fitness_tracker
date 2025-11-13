import 'package:flutter/material.dart';
import '../models/place_model.dart';
import '../services/place_service.dart';
import '../services/location_service.dart';

class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key});

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  final PlaceService _placeService = PlaceService();
  final LocationService _locationService = LocationService();
  List<Place> _userPlaces = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    await _placeService.init();
    setState(() {
      _userPlaces = _placeService.getAllUserPlaces();
      _isLoading = false;
    });
  }

  Future<void> _addPlace() async {
    // Formulaire pour ajouter un lieu
    String? name;
    PlaceType selectedType = PlaceType.other;
    double radius = 100;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        String tempName = '';
        PlaceType tempType = PlaceType.other;
        double tempRadius = 100;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ajouter un lieu'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Nom du lieu',
                        hintText: 'Ex: Mon Gym',
                      ),
                      onChanged: (value) => tempName = value,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<PlaceType>(
                      value: tempType,
                      decoration: const InputDecoration(
                        labelText: 'Type de lieu',
                      ),
                      items: PlaceType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(_getPlaceTypeName(type)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          tempType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Rayon (mètres)',
                        hintText: '100',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        tempRadius = double.tryParse(value) ?? 100;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'La position actuelle sera utilisée',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (tempName.isNotEmpty) {
                      Navigator.pop(context, {
                        'name': tempName,
                        'type': tempType,
                        'radius': tempRadius,
                      });
                    }
                  },
                  child: const Text('Ajouter'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      try {
        // Obtenir la position actuelle
        final position = await _locationService.getCurrentPosition();

        await _placeService.addUserPlace(
          name: result['name'],
          type: result['type'],
          latitude: position.latitude,
          longitude: position.longitude,
          radius: result['radius'],
        );

        await _loadPlaces();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lieu ajouté avec succès')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $e')),
          );
        }
      }
    }
  }

  Future<void> _deletePlace(String placeId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: const Text('Voulez-vous vraiment supprimer ce lieu ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _placeService.deletePlace(placeId);
      await _loadPlaces();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lieu supprimé')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes lieux'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _userPlaces.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_off,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucun lieu enregistré',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Ajoutez vos lieux favoris pour un suivi précis',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _userPlaces.length,
                  itemBuilder: (context, index) {
                    final place = _userPlaces[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(
                          _getPlaceIcon(place.type),
                          size: 32,
                          color: _getPlaceColor(place.type),
                        ),
                        title: Text(
                          place.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_getPlaceTypeName(place.type)),
                            if (place.address != null)
                              Text(
                                place.address!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            Text(
                              'Rayon: ${place.radius.toInt()}m',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deletePlace(place.id),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPlace,
        icon: const Icon(Icons.add_location),
        label: const Text('Ajouter un lieu'),
      ),
    );
  }

  String _getPlaceTypeName(PlaceType type) {
    switch (type) {
      case PlaceType.home:
        return 'Maison';
      case PlaceType.work:
        return 'Travail';
      case PlaceType.gym:
        return 'Gym';
      case PlaceType.park:
        return 'Parc';
      case PlaceType.restaurant:
        return 'Restaurant';
      case PlaceType.shop:
        return 'Magasin';
      case PlaceType.school:
        return 'École';
      case PlaceType.other:
        return 'Autre';
    }
  }

  IconData _getPlaceIcon(PlaceType type) {
    switch (type) {
      case PlaceType.home:
        return Icons.home;
      case PlaceType.work:
        return Icons.work;
      case PlaceType.gym:
        return Icons.fitness_center;
      case PlaceType.park:
        return Icons.park;
      case PlaceType.restaurant:
        return Icons.restaurant;
      case PlaceType.shop:
        return Icons.shopping_bag;
      case PlaceType.school:
        return Icons.school;
      case PlaceType.other:
        return Icons.place;
    }
  }

  Color _getPlaceColor(PlaceType type) {
    switch (type) {
      case PlaceType.home:
        return Colors.blue;
      case PlaceType.work:
        return Colors.orange;
      case PlaceType.gym:
        return Colors.red;
      case PlaceType.park:
        return Colors.green;
      case PlaceType.restaurant:
        return Colors.purple;
      case PlaceType.shop:
        return Colors.pink;
      case PlaceType.school:
        return Colors.indigo;
      case PlaceType.other:
        return Colors.grey;
    }
  }
}
