#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <algorithm>
#include <iomanip>

using namespace std;

struct Contact {
    string name;
    string phone;
    string email;
};

const string FILENAME = "contacts.txt";

// Helper function to convert a string to lowercase for case-insensitive search
string toLower(string str) {
    transform(str.begin(), str.end(), str.begin(), ::tolower);
    return str;
}

// Load all contacts from the file into a vector
vector<Contact> loadContacts() {
    vector<Contact> contacts;
    ifstream inFile(FILENAME);
    if (!inFile) return contacts;

    Contact c;
    // Reading fields separated by '|'
    while (getline(inFile, c.name, '|') &&
           getline(inFile, c.phone, '|') &&
           getline(inFile, c.email)) {
        contacts.push_back(c);
    }
    inFile.close();
    return contacts;
}

// Overwrite the file with the updated list of contacts
void saveAllContacts(const vector<Contact>& contacts) {
    ofstream outFile(FILENAME, ios::trunc);
    for (const auto& c : contacts) {
        outFile << c.name << "|" << c.phone << "|" << c.email << "\n";
    }
    outFile.close();
}

// 1. Add a new contact
void addContact() {
    Contact c;
    cin.ignore(); // Clear input buffer
    cout << "\nEnter Name: ";
    getline(cin, c.name);
    cout << "Enter Phone Number: ";
    getline(cin, c.phone);
    cout << "Enter Email Address: ";
    getline(cin, c.email);

    // Append directly to the file
    ofstream outFile(FILENAME, ios::app);
    if (outFile.is_open()) {
        outFile << c.name << "|" << c.phone << "|" << c.email << "\n";
        outFile.close();
        cout << "\n[Success] Contact saved permanently!\n";
    } else {
        cout << "\n[Error] Unable to open file for writing.\n";
    }
}

// 2. View all saved contacts
void viewContacts() {
    vector<Contact> contacts = loadContacts();
    if (contacts.empty()) {
        cout << "\nNo contacts found.\n";
        return;
    }

    cout << "\n-----------------------------------------------------------------\n";
    cout << left << setw(22) << "Name"
         << setw(18) << "Phone"
         << setw(25) << "Email" << "\n";
    cout << "-----------------------------------------------------------------\n";

    for (const auto& c : contacts) {
        cout << left << setw(22) << c.name
             << setw(18) << c.phone
             << setw(25) << c.email << "\n";
    }
    cout << "-----------------------------------------------------------------\n";
}

// 3. Search for a contact by name or phone
void searchContact() {
    vector<Contact> contacts = loadContacts();
    if (contacts.empty()) {
        cout << "\nNo contacts available to search.\n";
        return;
    }

    cin.ignore();
    string query;
    cout << "\nEnter Name or Phone Number to search: ";
    getline(cin, query);
    string lowerQuery = toLower(query);

    bool found = false;
    cout << "\nSearch Results:\n";
    for (const auto& c : contacts) {
        if (toLower(c.name).find(lowerQuery) != string::npos ||
            c.phone.find(query) != string::npos) {
            cout << "- Name: " << c.name
                 << " | Phone: " << c.phone
                 << " | Email: " << c.email << "\n";
            found = true;
        }
    }

    if (!found) {
        cout << "No matching contact found for \"" << query << "\".\n";
    }
}

// 4. Delete a contact by exact name
void deleteContact() {
    vector<Contact> contacts = loadContacts();
    if (contacts.empty()) {
        cout << "\nNo contacts available to delete.\n";
        return;
    }

    cin.ignore();
    string targetName;
    cout << "\nEnter the exact Name of the contact to delete: ";
    getline(cin, targetName);
    string lowerTarget = toLower(targetName);

    vector<Contact> updatedContacts;
    bool deleted = false;

    for (const auto& c : contacts) {
        if (toLower(c.name) == lowerTarget && !deleted) {
            deleted = true; // Skip adding this contact to the updated list
        } else {
            updatedContacts.push_back(c);
        }
    }

    if (deleted) {
        saveAllContacts(updatedContacts);
        cout << "\n[Success] Contact \"" << targetName << "\" has been deleted.\n";
    } else {
        cout << "\n[Not Found] No contact found with the name \"" << targetName << "\".\n";
    }
}

int main() {
    int choice;

    do {
        cout << "\n=== CONTACT MANAGEMENT SYSTEM ===\n";
        cout << "1. Add Contact\n";
        cout << "2. View All Contacts\n";
        cout << "3. Search Contact\n";
        cout << "4. Delete Contact\n";
        cout << "5. Exit\n";
        cout << "Enter your choice (1-5): ";
        
        if (!(cin >> choice)) {
            cin.clear();
            cin.ignore(10000, '\n');
            cout << "Invalid input. Please enter a number between 1 and 5.\n";
            continue;
        }

        switch (choice) {
            case 1: addContact(); break;
            case 2: viewContacts(); break;
            case 3: searchContact(); break;
            case 4: deleteContact(); break;
            case 5: cout << "Exiting program. Goodbye!\n"; break;
            default: cout << "Invalid choice. Please try again.\n";
        }
    } while (choice != 5);

    return 0;
}
