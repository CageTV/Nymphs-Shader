#include "Menu/MenuLinks.h"

#include "I18n/I18n.h"

namespace MenuLinks
{
	const char* GetUrl(Link link)
	{
		switch (link) {
		case Link::Website:
			return "https://nymphnerds.com";
		case Link::GitHub:
			return "https://github.com/Babyjawz/nymphs-savage-world";
		case Link::Discord:
			return "https://discord.gg/ezJVqBJvVj";
		}
		return "";
	}

	const char* GetLabel(Link link)
	{
		switch (link) {
		case Link::Website:
			return T("menu.home.website", "Website");
		case Link::GitHub:
			return T("menu.home.github", "GitHub");
		case Link::Discord:
			return T("menu.help.discord", "Discord");
		}
		return "";
	}

	void Open(Link link)
	{
		ShellExecuteA(nullptr, "open", GetUrl(link), nullptr, nullptr, SW_SHOWNORMAL);
	}
}
