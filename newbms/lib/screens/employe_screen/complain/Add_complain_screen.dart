import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:fluttertoast/fluttertoast.dart';

class AddComplainEmployeScreen extends StatefulWidget {
  final int buildingId;

  const AddComplainEmployeScreen({super.key, required this.buildingId});

  @override
  State<AddComplainEmployeScreen> createState() =>
      _AddComplainEmployeScreenState();
}

class _AddComplainEmployeScreenState extends State<AddComplainEmployeScreen> {
  // Contrôleurs de texte
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _complainTypeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _solutionController = TextEditingController();

  // Variables d'état
  String? selectedEmployeeId;
  String? selectedStatus;
  List<String> selectedFilePaths = [];
  List<Map<String, dynamic>> employees = [];
  bool isLoading = false;
  bool isLoadingEmployees = false;

  // Liste des statuts possibles
  final List<String> statuses = ["Ouvert", "En cours", "Résolu"];

  @override
  void initState() {
    super.initState();
    _getEmployees();
  }

  // Récupération des employés depuis l'API
  Future<void> _getEmployees() async {
    setState(() {
      isLoadingEmployees = true;
    });

    try {
      final response =
          await http.get(Uri.parse('http://localhost:8000/api/listEmployees'));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (data['employees'] != null && data['employees'].isNotEmpty) {
          setState(() {
            employees = List<Map<String, dynamic>>.from(
              data['employees']
                  .where((e) => e["user_type"] == "E")
                  .map((e) => {"id": e["user_id"], "name": e["user_name"]}),
            );
            isLoadingEmployees = false;
          });
        } else {
          Fluttertoast.showToast(msg: "Aucun employé trouvé.");
        }
      } else {
        Fluttertoast.showToast(msg: "Erreur lors du chargement des employés.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur réseau: $e");
      setState(() {
        isLoadingEmployees = false;
      });
    }
  }

  // Sélection de fichiers
  Future<void> _pickFile() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(allowMultiple: true);

    if (result != null) {
      setState(() {
        selectedFilePaths = result.paths.whereType<String>().toList();
      });
    } else {
      Fluttertoast.showToast(msg: "Aucun fichier sélectionné.");
    }
  }

  // Sauvegarde de la réclamation
  Future<void> _addComplain() async {
    if (_titleController.text.isEmpty ||
        _complainTypeController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _solutionController.text.isEmpty ||
        selectedEmployeeId == null ||
        selectedStatus == null) {
      Fluttertoast.showToast(msg: "Tous les champs sont requis !");
      return;
    }

    setState(() {
      isLoading = true;
    });

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('http://127.0.0.1:8000/api/addComplain'),
    );

    // Ajout des champs de formulaire
    request.fields['compl_assigned_to'] = selectedEmployeeId!;
    request.fields['compl_job_status'] = selectedStatus!;
    request.fields['compl_title'] = _titleController.text;
    request.fields['compl_type'] = _complainTypeController.text;
    request.fields['compl_description'] = _descriptionController.text;
    request.fields['compl_solution'] = _solutionController.text;
    request.fields['building_id'] = widget.buildingId.toString();

    // Ajout des fichiers avec leur type MIME
    if (selectedFilePaths.isNotEmpty) {
      for (var filePath in selectedFilePaths) {
        final file = File(filePath);
        final mimeType = lookupMimeType(filePath);

        request.files.add(
          await http.MultipartFile.fromPath(
            'compl_pictures[]',
            file.path,
            contentType: mimeType != null ? MediaType.parse(mimeType) : null,
          ),
        );
      }
    }

    try {
      final response = await request.send();
      final responseData = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        var data = json.decode(responseData.body);
        Fluttertoast.showToast(msg: data['msg'] ?? "Réclamation ajoutée !");
        Navigator.pop(context); // Ferme le BottomSheet après succès
      } else {
        Fluttertoast.showToast(msg: "Erreur lors de l'ajout de la réclamation");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur réseau: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      height: MediaQuery.of(context).size.height * 0.75,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                "Add New Complain",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 15),

            // Dropdown pour sélectionner un employé
            isLoadingEmployees
                ? const Center(child: CircularProgressIndicator())
                : DropdownButtonFormField<String>(
                    value: selectedEmployeeId,
                    hint: const Text("Select Employee"),
                    onChanged: (value) {
                      setState(() {
                        selectedEmployeeId = value;
                      });
                    },
                    items: employees.map((emp) {
                      return DropdownMenuItem<String>(
                        value: emp['id'].toString(),
                        child: Text(emp['name']),
                      );
                    }).toList(),
                    decoration: const InputDecoration(labelText: "Employee"),
                  ),
            const SizedBox(height: 10),

            // Dropdown pour sélectionner le statut
            DropdownButtonFormField<String>(
              value: selectedStatus,
              hint: const Text("Select Status"),
              onChanged: (value) {
                setState(() {
                  selectedStatus = value;
                });
              },
              items: statuses.map((status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              decoration: const InputDecoration(labelText: "Status"),
            ),
            const SizedBox(height: 10),

            // Champ pour le titre
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 10),

            // Champ pour le type de réclamation
            TextField(
              controller: _complainTypeController,
              decoration: const InputDecoration(labelText: "Complain Type"),
            ),
            const SizedBox(height: 10),

            // Champ pour la description
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
            const SizedBox(height: 10),

            // Champ pour la solution
            TextField(
              controller: _solutionController,
              decoration: const InputDecoration(labelText: "Solution"),
              maxLines: 3,
            ),
            const SizedBox(height: 10),

            // Bouton pour ajouter des fichiers
            ElevatedButton(
              onPressed: _pickFile,
              child: const Text("Add Files"),
            ),
            const SizedBox(height: 10),

            // Affichage des fichiers sélectionnés
            if (selectedFilePaths.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: selectedFilePaths.map((path) {
                  return Text("Selected File: ${path.split('/').last}");
                }).toList(),
              ),
            const SizedBox(height: 20),

            // Bouton pour enregistrer
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _addComplain,
                    child: const Text("Add Complain"),
                  ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _complainTypeController.dispose();
    _descriptionController.dispose();
    _solutionController.dispose();
    super.dispose();
  }
}