import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/ticket_service.dart';
import '../widgets/user_profile_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService authService = AuthService();
  final TicketService ticketService = TicketService();

  List<dynamic> tickets = [];
  bool isLoading = true;
  bool isUserLoading = true;

  Map<int, String> aiSuggestions = {};

  @override
  void initState() {
    super.initState();
    loadUserAndTickets();
  }

  Future<void> loadUserAndTickets() async {
    await authService.loadUser();
    await fetchTickets();
    setState(() => isUserLoading = false);
  }

  Future<void> fetchTickets() async {
    try {
      final data = await ticketService.getTickets();
      setState(() {
        tickets = data;
        isLoading = false;
        for (var ticket in tickets) {
          final ticketId = ticket['id'] as int;
          aiSuggestions.putIfAbsent(ticketId, () => '');
        }
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching tickets: $e")),
      );
    }
  }

  void logout() async {
    await authService.logout();
    Navigator.pushReplacementNamed(context, '/login');
  }

  void createOrEditTicket({Map<String, dynamic>? ticket}) {
    final titleController = TextEditingController(text: ticket?['title'] ?? '');
    final descController = TextEditingController(text: ticket?['description'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ticket == null ? "New Ticket" : "Edit Ticket"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: "Title")),
            TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              if (ticket == null) {
                await ticketService.createTicket(titleController.text, descController.text);
              } else {
                await ticketService.updateTicket(ticket['id'] as int, titleController.text, descController.text);
              }
              await fetchTickets();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void deleteTicket(int ticketId) async {
    await ticketService.deleteTicket(ticketId);
    setState(() => aiSuggestions.remove(ticketId));
    await fetchTickets();
  }

  Future<void> fetchAISuggestion(int ticketId) async {
    try {
      final suggestion = await ticketService.getAISuggestion(ticketId);
      setState(() => aiSuggestions[ticketId] = suggestion);
    } catch (e) {
      setState(() => aiSuggestions[ticketId] = "Failed to fetch suggestion");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isUserLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Support-Ticketing"),
        actions: [
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // User Profile Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: UserProfileWidget(
                  name: authService.currentUser?['name'] ?? 'Unknown',
                  email: authService.currentUser?['email'] ?? 'no-email@example.com',
                ),
              ),
            ),

            // Ticket List
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tickets.isEmpty
                      ? const Center(
                          child: Text(
                            "No tickets yet",
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: tickets.length,
                          itemBuilder: (context, index) {
                            final ticket = tickets[index];
                            final ticketId = ticket['id'] as int;
                            final suggestion = aiSuggestions[ticketId];

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 2,
                              child: ListTile(
                                title: Text(ticket['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ticket['description']),
                                    const SizedBox(height: 8),
                                    suggestion != null && suggestion.isNotEmpty
                                        ? Text(
                                            "AI Suggestion: $suggestion",
                                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
                                          )
                                        : TextButton(
                                            onPressed: () => fetchAISuggestion(ticketId),
                                            child: const Text("Get AI Suggestion"),
                                          ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => createOrEditTicket(ticket: ticket),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => deleteTicket(ticketId),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Create Ticket",
        onPressed: () => createOrEditTicket(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
