--
-- Name:        xbox360/_preload.lua
-- Purpose:     Define the Xbox 360 APIs
-- Author:      Emilio López
-- Copyright:   (c) 2013-2026 Emilio López
--

	local p = premake
	local api = p.api

--
-- Register the Xbox 360 extension
--

	p.XBOX360 = "xbox360"

	api.addAllowed("system", p.XBOX360)
	api.addAllowed("architecture", { "x86", "x64" })
	api.addAllowed("vectorextensions", { "altivec" })

	local osoption = p.option.get("os")
	if osoption ~= nil then
		table.insert(osoption.allowed, { "xbox360",  "XBOX360" })
	end

	-- Add system tags for XBOX360
	os.systemTags[p.XBOX360] = { "xbox360" }

	-- The XDK only selects the static runtime when the generated configuration is named exactly Debug or Release
	filter { "system:xbox360" }
		staticruntime "On"

	filter { "system:xbox360", "configurations:Debug" }
		runtime "Debug"

	filter { "system:xbox360", "configurations:Release" }
		runtime "Release"

	filter { "system:xbox360", "kind:ConsoleApp or WindowedApp" }
		targetextension ".xex"
		
	filter { "system:xbox360", "kind:SharedLib" }
		targetprefix ""
		targetextension ".dll"
		implibextension ".lib"

	filter { "system:xbox360", "kind:StaticLib" }
		targetprefix ""
		targetextension ".lib"
	
--
-- Register Xbox 360 properties
--

-- Compilation properties

	-- Reserve VMX registers VR64 through VR95 for the title
	api.register {
		name = "registerreservation",
		scope = "config",
		kind = "boolean",
	}
	
	-- Show estimated pipeline cycle counts in the assembly listing (/FAcs)
	api.register {
		name = "analyzestalls",
		scope = "config",
		kind = "boolean",
	}
	
	-- Choose where to insert profiling calls
	api.register {
		name = "callattributedprofiling",
		scope = "config",
		kind = "string",
		allowed = {
			"disabled",
			"callcap", -- Call profiler within function calls
			"fastcap", -- Call profiler around function calls
		},
	}
	
	-- Omit trap instructions around integer division
	api.register {
		name = "trapintegerdivides",
		scope = "config",
		kind = "boolean",
	}
	
	-- Run an extra scheduling pass before register allocation
	api.register {
		name = "prescheduling",
		scope = "config",
		kind = "boolean",
	}
	
	-- Allow the compiler to reorder inline assembly instructions
	api.register {
		name = "inlineassembly",
		scope = "config",
		kind = "boolean",
	}

-- XEX properties
	
	-- Override the output filename of the XEX image
	api.register {
		name = "xexoutput",
		scope = "config",
		kind = "string",
		tokens = true,
	}
	
	-- Use an XML file to override the XEX image settings
	api.register {
		name = "configfile",
		scope = "config",
		kind = "string",
		tokens = true,
	}
	
	api.alias("configfile", "configFile")
	
	-- Set the Xbox 360 title ID
	api.register {
		name = "titleid",
		scope = "config",
		kind = "string",
	}

	-- Set the test System Link key as 32 hexadecimal digits, e.g. "ABCDEF0102030405060708a1b2b3c4d5"
	api.register {
		name = "lankey",
		scope = "config",
		kind = "string",
	}
	
	-- Set the image load address on a 64 KB boundary (e.g. 0x88000000)
	api.register {
		name = "baseaddress",
		scope = "config",
		kind = "string",
	}
	
	-- Set the initial size of the default process heap
	api.register {
		name = "heapsize",
		scope = "config",
		kind = "string",
	}
	
	-- Set the memory reserved for enumerators and other system processes
	api.register {
		name = "workspacesize",
		scope = "config",
		kind = "string",
	}
	
	-- Embed binary resources as additional XEX sections
	api.register {
		name = "additionalsections",
		scope = "config",
		kind = "string",
	}
	
	-- Include exported symbol names in the XEX image
	api.register {
		name = "exportbyname",
		scope = "config",
		kind = "boolean",
	}
	
	-- Prevent the optical drive from being mapped to CdRom0:\
	api.register {
		name = "opticaldiscdrivemapping",
		scope = "config",
		kind = "boolean",
	}
	
	-- Mark the title as incompatible with PAL 50 Hz
	api.register {
		name = "pal50incompatible",
		scope = "config",
		kind = "boolean",
	}
	
	-- Enable system support for titles spanning multiple discs
	api.register {
		name = "multidisctitle",
		scope = "config",
		kind = "boolean",
	}
	
	-- Adjust controller disconnect notifications for Big Button Pads
	api.register {
		name = "preferbigbuttoninput",
		scope = "config",
		kind = "boolean",
	}
	
	-- Use IP addresses for cross-platform System Link play
	api.register {
		name = "crossplatformsystemlink",
		scope = "config",
		kind = "boolean",
	}
	
	-- Allow the title to retrieve Xbox Live avatar metadata
	api.register {
		name = "allowavatargetmetadata",
		scope = "config",
		kind = "boolean",
	}
	
	-- Allow the title to reassign users to controllers with XInputRemap
	api.register {
		name = "allowcontrollerswapping",
		scope = "config",
		kind = "boolean",
	}
	
	-- Require the extended Xbox Live experience
	api.register {
		name = "requirefullexperience",
		scope = "config",
		kind = "boolean",
	}
	
	-- Allow the title to prompt users to switch to game chat
	api.register {
		name = "gamevoicerequiredui",
		scope = "config",
		kind = "boolean",
	}

-- Deployment properties

	-- Choose between copying files to the console and emulating them from the PC
	api.register {
		name = "deployment",
		scope = "config",
		kind = "string",
		allowed = {
			"copytohdd",
			"emulatehdd",
		},
	}
	
	-- Suppress the deployment tool's startup banner and information messages
	api.register {
		name = "nostartupbanner",
		scope = "config",
		kind = "boolean",
	}
	
	-- Skip deployment when building the project
	api.register {
		name = "buildnodeploy",
		scope = "config",
		kind = "boolean",
	}
	
	-- Show progress while deploying files
	api.register {
		name = "showdeployprogress",
		scope = "config",
		kind = "boolean",
	}
	
	-- Copy files even when their sizes and timestamps match
	api.register {
		name = "deployforce",
		scope = "config",
		kind = "boolean",
	}
	
	-- Choose how accurately to emulate DVD seek times
	api.register {
		name = "dvdemulationtype",
		scope = "config",
		kind = "string",
		allowed = {
			"zero",
			"typical",
			"accurate",
		},
	}
	
	-- Specify which files to deploy and where to put them
	api.register {
		name = "deploymentfiles",
		scope = "config",
		kind = "string",
		tokens = true,
	}
	
	-- Set the destination directory on the console
	api.register {
		name = "deploymentroot",
		scope = "config",
		kind = "string",
		tokens = true,
	}
	
	-- Specify the .xgd disc layout for accurate DVD seek times
	api.register {
		name = "layoutfile",
		scope = "config",
		kind = "string",
		tokens = true,
	}
	
	return function(cfg)
		return (cfg.system == p.XBOX360)
	end
