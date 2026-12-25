#include "PCH.h"

// CASM 2, by tonycubed2: quickload support for the game's own autosaves.
//
// A script can only load a save by its exact name, and the game gives scripts no way to learn the name of
// an autosave. SKSE tells plugins the name of every save as it is written or loaded, so this plugin remembers
// the last one and hands it to the script (CASMNative.GetNewestSave). Nothing in the game is patched.
// Without this plugin the script falls back to the last numbered CASM save.
// CommonLib closes the game when the Address Library file for the running game is missing, so that is checked
// first: without the file (or on Skyrim VR) this plugin loads and does nothing.
//
// Log: Documents\My Games\Skyrim Special Edition\SKSE\CASM.log

SKSEPluginInfo(
	.Version = REL::Version{ 2, 0, 0, 0 },
	.Name = "CASM"sv,
	.Author = "tonycubed2"sv,
	.StructCompatibility = SKSE::StructCompatibility::Independent,
	.RuntimeCompatibility = SKSE::VersionIndependence::AddressLibrary)

namespace
{
	std::mutex  g_lock;
	std::string g_newest;  // file name without ".ess"

	std::string NameFrom(const SKSE::MessagingInterface::Message* a_msg)
	{
		if (!a_msg->data || a_msg->dataLen == 0) {
			return {};
		}
		const auto* text = static_cast<const char*>(a_msg->data);
		std::string name(text, strnlen(text, a_msg->dataLen));
		if (name.size() >= 4 && _stricmp(name.c_str() + name.size() - 4, ".ess") == 0) {
			name.resize(name.size() - 4);
		}
		return name;
	}

	void OnMessage(SKSE::MessagingInterface::Message* a_msg)
	{
		switch (a_msg->type) {
		case SKSE::MessagingInterface::kSaveGame:
		case SKSE::MessagingInterface::kPreLoadGame:
			if (auto name = NameFrom(a_msg); !name.empty()) {
				SKSE::log::info("{}: {}", a_msg->type == SKSE::MessagingInterface::kSaveGame ? "saved" : "loaded", name);
				std::scoped_lock lock(g_lock);
				g_newest = std::move(name);
			}
			break;
		case SKSE::MessagingInterface::kNewGame:
			{
				// another character: never load the previous one's save
				std::scoped_lock lock(g_lock);
				g_newest.clear();
			}
			break;
		case SKSE::MessagingInterface::kDeleteGame:
			{
				const auto       name = NameFrom(a_msg);
				std::scoped_lock lock(g_lock);
				if (!name.empty() && _stricmp(name.c_str(), g_newest.c_str()) == 0) {
					g_newest.clear();
				}
			}
			break;
		default:
			break;
		}
	}

	RE::BSFixedString GetNewestSave(RE::StaticFunctionTag*)
	{
		std::scoped_lock lock(g_lock);
		return RE::BSFixedString(g_newest.c_str());
	}

	// same file CommonLib (REL::IDDB::load) opens
	bool AddressLibraryPresent(const REL::Version& a_game)
	{
		const bool      ae = a_game[0] == 1 && a_game[1] >= 6;
		std::error_code ec;
		return std::filesystem::exists(
			std::format("Data/SKSE/Plugins/version{}-{}.bin", ae ? "lib" : "", a_game.string()), ec);
	}

	bool RegisterFunctions(RE::BSScript::IVirtualMachine* a_vm)
	{
		a_vm->RegisterFunction("GetNewestSave", "CASMNative", GetNewestSave);
		SKSE::log::info("script function registered");
		return true;
	}
}

SKSEPluginLoad(const SKSE::LoadInterface* a_skse)
{
	const auto game = a_skse->RuntimeVersion();
	if ((game[0] == 1 && game[1] == 4) || !AddressLibraryPresent(game)) {
		return true;  // returning false would make SKSE show an error box and offer to quit
	}

	SKSE::Init(a_skse);
	spdlog::set_level(spdlog::level::info);
	spdlog::flush_on(spdlog::level::info);
	SKSE::log::info("CASM 2 loading; game runtime {}", REL::Module::get().version().string());
	SKSE::GetMessagingInterface()->RegisterListener(OnMessage);
	return SKSE::GetPapyrusInterface()->Register(RegisterFunctions);
}
