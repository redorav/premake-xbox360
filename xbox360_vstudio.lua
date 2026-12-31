--
-- xbox360/xbox360_vstudio.lua
-- Xbox 360 integration for Visual Studio
-- Author: Emilio López
-- Copyright (c) 2012-2026 Emilio López
--

	local p = premake
	local vstudio = p.vstudio

	-- A workspace-wide host architecture can take precedence over the console platform
	p.override(vstudio, "archFromConfig", function(base, cfg, win32)
		local architectures = iif(_ACTION < "vs2010", vstudio.vs200x_architectures, vstudio.vs2010_architectures)
		if cfg.system == p.XBOX360 and architectures then
			return architectures[cfg.system]
		else
			return base(cfg, win32)
		end
	end)
