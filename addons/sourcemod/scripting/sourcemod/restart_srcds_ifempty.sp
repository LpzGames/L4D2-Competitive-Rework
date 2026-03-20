#pragma semicolon 1
#include <sourcemod>

Handle g_hEmptyTimer = INVALID_HANDLE;
bool g_bHadHumans = false;
bool g_bMapChanging = false;

public Plugin myinfo =
{
    name = "L4D2 Server Restarter",
    author = "billylpz",
    description = "Crashes server 30s after becoming empty to force a full srcds restart",
    version = "1.0"
};

public void OnPluginStart()
{
    SetConVarInt(FindConVar("sv_hibernate_when_empty"), 0);
}

public void OnMapStart()
{
    g_bHadHumans = false;
    g_bMapChanging = false;

    if (g_hEmptyTimer != INVALID_HANDLE)
    {
        KillTimer(g_hEmptyTimer);
        g_hEmptyTimer = INVALID_HANDLE;
    }
}

public void OnMapEnd()
{
    g_bMapChanging = true;
}

public void OnClientPutInServer(int client)
{
    if (!IsFakeClient(client))
    {
        g_bHadHumans = true;

        // Cancel the timer if a player joins
        if (g_hEmptyTimer != INVALID_HANDLE)
        {
            KillTimer(g_hEmptyTimer);
            g_hEmptyTimer = INVALID_HANDLE;
            PrintToServer("[Restarter] Player joined, canceling crash timer");
        }
    }
}

public void OnClientDisconnect_Post(int client)
{
    if (!g_bHadHumans || g_bMapChanging)
        return;

    // Check if any human players are still connected
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && !IsFakeClient(i))
            return;
    }

    // If a timer already exists, do not create another one
    if (g_hEmptyTimer == INVALID_HANDLE)
    {
        g_hEmptyTimer = CreateTimer(30.0, RestartIfStillEmpty);
        PrintToServer("[Restarter] Server empty, crash scheduled in 30s");
    }
}

public Action RestartIfStillEmpty(Handle timer)
{
    g_hEmptyTimer = INVALID_HANDLE;

    if (g_bMapChanging)
        return Plugin_Stop;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && !IsFakeClient(i))
            return Plugin_Stop;
    }

    PrintToServer("[Restarter] Server still empty, crashing now");
    CrashServer();

    return Plugin_Stop;
}

void CrashServer()
{
    SetCommandFlags("crash", GetCommandFlags("crash") & ~FCVAR_CHEAT);
    ServerCommand("crash");
}
