
--
-- Create an Xbox 360 namespace to isolate the additions
-- Author: Emilio López
-- Copyright (c) 2012-2026 Emilio López
--
local p = premake

if not p.modules.xbox360 then

	include ( "_preload.lua" )

	require ("vstudio")
	p.modules.xbox360 = {}

	if _ACTION < "vs2015" then
		filter { "configurations:xbox360" }
			system "xbox360"
	end

	include("xbox360_vcxproj.lua")
	include("xbox360_vstudio.lua")
	
end

return p.modules.xbox360
