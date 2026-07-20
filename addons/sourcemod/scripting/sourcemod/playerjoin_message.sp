#pragma semicolon 1
#include <sourcemod>

public Plugin myinfo =
{
	name = "Player Joined Notifier",
	author = "billy",
	description = "Notifies when a new player has joined the game.",
	version = "1.0"
};

public void OnClientPutInServer(int client) {
	if (IsFakeClient(client)) // if bot, no show any notify.
		return;

	for (int i = 1; i <= MaxClients; i++) {
		if (IsClientInGame(i) && !IsFakeClient(i) && i != client) {
			PrintToChat(i, "\x04%N\x01 Joined The Game.", client);
		}
	}
}