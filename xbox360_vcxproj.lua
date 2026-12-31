--
-- xbox360/xbox360_vcxproj.lua
-- Xbox 360 integration for Visual Studio
-- Author: Emilio López
-- Copyright (c) 2012-2026 Emilio López
--

	local p = premake

	local xbox360 = p.modules.xbox360
	local vc2010 = p.vstudio.vc2010
	local vc200x = p.vstudio.vc200x
	local vstudio = p.vstudio

--
-- Register the Xbox 360 platform
--

	-- Interestingly the Xbox 360 XDK requires VS2010 to be installed but works on any Visual Studio version
	if vstudio.vs200x_architectures ~= nil then
		vstudio.vs200x_architectures[p.XBOX360] = "Xbox 360"
	end

	if vstudio.vs2010_architectures ~= nil then
		vstudio.vs2010_architectures[p.XBOX360] = "Xbox 360"
	end
	
	-- Keep explicit platform names in the configuration and let Premake handle an implicit platform
	premake.override(vstudio, "projectPlatform", function(oldfn, cfg)
	
		if cfg.system == premake.XBOX360 and cfg.platform then
			return cfg.buildcfg .. " " .. cfg.platform
		else
			return oldfn(cfg)
		end
		
	end)
	
--
-- Extend globals
--

	-- TODO We need to do per config global here
	premake.override(vc2010, "keyword", function(oldfn, cfg)
	
		if cfg.system == premake.XBOX360 then
			vc2010.element("Keyword", nil, "Xbox360Proj")
		else
			return oldfn(cfg)
		end
	
	end)

--
-- Extend generateDebugInformation
--
	
	premake.override(vc2010, "generateDebugInformation", function(oldfn, cfg)
	
		if cfg.system == premake.XBOX360 then
			if cfg.symbols == "Off" then
				vc2010.element("GenerateDebugInformation", nil, "false")
			elseif cfg.symbols ~= "Default" then
				vc2010.element("GenerateDebugInformation", nil, "true")
			end
		else
			return oldfn(cfg)
		end
	
	end)

	
--
-- Extend configurationProperties
--

	premake.override(vc2010.elements, "configurationProperties", function(oldfn, cfg)
		local elements = oldfn(cfg)
		if cfg.kind ~= p.UTILITY and cfg.system == premake.XBOX360 then
			elements = table.join(elements, {
				xbox360.imageXexOutput,
			})
		end
		return elements
	end)
	
	function xbox360.imageXexOutput(cfg)	
		if cfg.xexoutput ~= nil then
			vc2010.element("ImageXexOutput", nil, "%s", cfg.xexoutput)
		end
	end
	
	premake.override(vc2010.elements, "outputProperties", function(oldfn, cfg)
		local elements = oldfn(cfg)
		if cfg.system == premake.XBOX360 then
			elements = table.join(elements, {
				xbox360.deploymentroot,
			})
		end
		return elements
	end)
	
	function xbox360.deploymentroot(cfg)
		if cfg.deploymentroot ~= nil then
			vc2010.element("RemoteRoot", nil, "%s", cfg.deploymentroot)
		end
	end
	
--
-- Extend itemDefinitionGroup
--
	
	premake.override(vc2010.elements, "itemDefinitionGroup", function(oldfn, cfg)
		local elements = oldfn(cfg)
		if cfg.kind ~= p.UTILITY and cfg.system == premake.XBOX360 then
			elements = table.join(elements, {
				xbox360.deployConfig,
				xbox360.imageXex,
			})
		end
		return elements
	end)
	
--
-- Deployment Configuration
--
	
	function xbox360.deployConfig(cfg)
		p.push('<Deploy>')
		
		if cfg.deployment ~= nil then
			if cfg.deployment == "copytohdd" then
				vc2010.element("DeploymentType", nil, "CopyToHardDrive")
			elseif cfg.deployment == "emulatehdd" then
				vc2010.element("DeploymentType", nil, "EmulateHardDrive")
			end
		end
		
		if cfg.nostartupbanner ~= nil then
			vc2010.element("SuppressStartupBanner", nil, iif(cfg.nostartupbanner, "true", "false"))
		end
		
		if cfg.buildnodeploy ~= nil then
			vc2010.element("ExcludedFromBuild", nil, iif(cfg.buildnodeploy, "true", "false"))
		end
		
		if cfg.showdeployprogress ~= nil then
			vc2010.element("Progress", nil, iif(cfg.showdeployprogress, "true", "false"))
		end
		
		if cfg.deployforce ~= nil then
			vc2010.element("ForceCopy", nil, iif(cfg.deployforce, "true", "false"))
		end
		
		if cfg.dvdemulationtype ~= nil then
			local value = nil
			if cfg.dvdemulationtype == "zero" then
				value = "ZeroSeekTimes"
			elseif cfg.dvdemulationtype == "typical" then
				value = "TypicalSeekTimes"
			elseif cfg.dvdemulationtype == "accurate" then
				value = "AccurateSeekTimes"
			end
			
			if value then
				vc2010.element("DvdEmulationType", nil, value)
			end
		end
		
		if cfg.deploymentfiles ~= nil then
			vc2010.element("DeploymentFiles", nil, cfg.deploymentfiles)
		else
			vc2010.element("DeploymentFiles", nil, "$(RemoteRoot)=$(ImagePath);")
		end
		
		p.pop('</Deploy>')
	end
	
--
-- Xex Image Configuration
--
	
	function xbox360.imageXex(cfg)
		p.push('<ImageXex>')
		
		if cfg.configfile ~= nil then
			vc2010.element("ConfigurationFile", nil, "%s", cfg.configfile)
		end
		
		if cfg.titleid ~= nil then
			vc2010.element("TitleID", nil, "%s", tostring(cfg.titleid))
		end
		
		if cfg.lankey ~= nil then
			vc2010.element("LanKey", nil, "%s", tostring(cfg.lankey))
		end
		
		if cfg.baseaddress ~= nil then
			vc2010.element("BaseAddress", nil, "%s", cfg.baseaddress)
		end
		
		if cfg.heapsize ~= nil then
			vc2010.element("HeapSize", nil, "%s", cfg.heapsize)
		end
		
		if cfg.workspacesize ~= nil then
			vc2010.element("WorkspaceSize", nil, "%s", cfg.workspacesize)
		end
		
		if cfg.additionalsections ~= nil then
			vc2010.element("AdditionalSections", nil, "%s", cfg.additionalsections)
		end
		
		if cfg.exportbyname ~= nil then
			vc2010.element("ExportByName", nil, "%s", iif(cfg.exportbyname, "true", "false"))
		end
		
		if cfg.opticaldiscdrivemapping ~= nil then
			vc2010.element("OpticalDiscDriveMapping", nil, "%s", iif(cfg.opticaldiscdrivemapping, "true", "false"))
		end
		
		if cfg.pal50incompatible ~= nil then
			vc2010.element("Pal50Incompatible", nil, "%s", iif(cfg.pal50incompatible, "true", "false"))
		end
		
		if cfg.multidisctitle ~= nil then
			vc2010.element("MultiDiscTitle", nil, "%s", iif(cfg.multidisctitle, "true", "false"))
		end
		
		if cfg.preferbigbuttoninput ~= nil then
			vc2010.element("PreferBigButtonInput", nil, "%s", iif(cfg.preferbigbuttoninput, "true", "false"))
		end
		
		if cfg.crossplatformsystemlink ~= nil then
			vc2010.element("CrossPlatformSystemLink", nil, "%s", iif(cfg.crossplatformsystemlink, "true", "false"))
		end
		
		if cfg.allowavatargetmetadata ~= nil then
			vc2010.element("AllowAvatarGetMetadata", nil, "%s", iif(cfg.allowavatargetmetadata, "true", "false"))
		end
		
		if cfg.allowcontrollerswapping ~= nil then
			vc2010.element("AllowControllerSwapping", nil, "%s", iif(cfg.allowcontrollerswapping, "true", "false"))
		end
		
		if cfg.requirefullexperience ~= nil then
			vc2010.element("RequireFullExperience", nil, "%s", iif(cfg.requirefullexperience, "true", "false"))
		end
		
		if cfg.gamevoicerequiredui ~= nil then
			vc2010.element("GameVoiceRequiredUI", nil, "%s", iif(cfg.gamevoicerequiredui, "true", "false"))
		end
		
		p.pop('</ImageXex>')
	end

	
	-- If any value is specified it confuses Visual Studio into thinking it's not an Xbox 360 project
	premake.override(vc2010, "platformToolset", function(oldfn, cfg)
		if cfg.system == premake.XBOX360 then			
			-- This was the last version of the Xbox 360 SDK. Not sure if other versions would be present
			vc2010.element("PlatformToolset", nil, "2010-01")
		else
			return oldfn(cfg)
		end
	end)
	
--
-- Run the Xbox 360 XDK tasks in 32-bit MSBuild. This fixes the issue that on 64-bit Visual Studio versions the 32-bit compilerProperties
-- cannot be launched. With this we ensure any version of VS is compatible
--

	premake.override(vc2010, "importLanguageTargets", function(oldfn, prj)
		oldfn(prj)

		if _ACTION >= "vs2022" then
			for cfg in p.project.eachconfig(prj) do
				if cfg.system == premake.XBOX360 and cfg.kind ~= p.UTILITY and not vstudio.isMakefile(cfg) then
					xbox360.msbuildTargets()
					break
				end
			end
		end
	end)

	function xbox360.msbuildTargets()
		-- Replace the dependency lists after Microsoft.Cpp.targets has defined them. The 32-bit child evaluates the same project with the original XDK targets
		local actions = { "Build", "Rebuild", "Clean" }
		p.push([[<PropertyGroup Condition="'$(Platform)' == 'Xbox 360' and $([System.Environment]::Is64BitProcess) and '$(DesignTimeBuild)' != 'true' and '$(ConfigurationType)' != 'Makefile' and '$(ConfigurationType)' != 'Utility'">]])
		p.w([[<_Xbox360MSBuild>&quot;$(MSBuildToolsPath32)\MSBuild.exe&quot; &quot;$(MSBuildProjectFullPath)&quot; /nologo /v:minimal /p:Configuration=&quot;$(Configuration)&quot; /p:Platform=&quot;$(Platform)&quot; /p:BuildProjectReferences=$(BuildProjectReferences) /p:DefaultConsole=&quot;$(DefaultConsole)&quot;</_Xbox360MSBuild>]])
		for _, action in ipairs(actions) do
			p.w("<%sDependsOn>Xbox360%s</%sDependsOn>", action, action, action)
		end
		p.pop("</PropertyGroup>")

		-- The child builds a project directly, so pass the parent solution paths
		local environment = "SolutionDir=$(SolutionDir);SolutionPath=$(SolutionPath);SolutionName=$(SolutionName);SolutionFileName=$(SolutionFileName);SolutionExt=$(SolutionExt)"
		for _, action in ipairs(actions) do
			p.push([[<Target Name="Xbox360%s" Condition="'$(_Xbox360MSBuild)' != ''">]], action)
			p.w([[<Exec Command="$(_Xbox360MSBuild) /t:%s" EnvironmentVariables="%s" />]], action, environment)
			p.pop("</Target>")
		end

		-- The XDK calls CL directly, so let the child compile the selection and skip it in the parent
		p.push([[<Target Name="Xbox360ClCompile" BeforeTargets="ClCompile" Condition="'$(_Xbox360MSBuild)' != ''">]])
		p.w([[<Exec Command="$(_Xbox360MSBuild) /t:ClCompile" EnvironmentVariables="%s;SelectedFiles=$([MSBuild]::Escape('$(SelectedFiles)'))" />]], environment)
		p.push("<ItemGroup>")
		-- An escaped file list can leave the parent selection empty. The XDK still calls CL unless a batch is explicitly excluded
		p.w([[<ClCompile Include="$(SelectedFiles)" Condition="'@(ClCompile)' == ''" />]])
		p.push("<ClCompile>")
		p.w("<ExcludedFromBuild>true</ExcludedFromBuild>")
		p.pop("</ClCompile>")
		p.pop("</ItemGroup>")
		p.pop("</Target>")
	end

--
-- Extend clCompile
--

	premake.override(vc2010.elements, "clCompile", function(oldfn, cfg)
		local elements = oldfn(cfg)
		if cfg.system == premake.XBOX360 then
			elements = table.join(elements, {
				xbox360.compilerProperties
			})
		end
		return elements
	end)
	
	function xbox360.compilerProperties(cfg)
	
		if cfg.registerreservation then
			vc2010.element("RegisterReservation", nil, "%s", tostring(cfg.registerreservation))
		end
		
		if cfg.analyzestalls then
			vc2010.element("AnalyzeStalls", nil, "%s", tostring(cfg.analyzestalls))
		end
		
		if cfg.callattributedprofiling then
			vc2010.element("CallAttributedProfiling", nil, "%s", (cfg.callattributedprofiling:gsub("^%l", string.upper)))
		end
		
		if cfg.trapintegerdivides then
			vc2010.element("TrapIntegerDividesOptimization", nil, "%s", tostring(cfg.trapintegerdivides))
		end
	
		if cfg.prescheduling then
			vc2010.element("PreschedulingOptimization", nil, "%s", tostring(cfg.prescheduling))
		end
		
		if cfg.inlineassembly then
			vc2010.element("InlineAssemblyOptimization", nil, "%s", tostring(cfg.inlineassembly))
		end
	
	end
	
--
-- Target extension
--
	
	premake.override(vc2010, "targetExt", function(oldfn, cfg)
	
		local ext = cfg.buildtarget.extension

		if cfg.system == premake.XBOX360 and ext == '' then
		
			if cfg.kind == "ConsoleApp" or cfg.kind == "WindowedApp" then
				cfg.buildtarget.extension = ".exe"
			elseif cfg.kind == "StaticLib" then
				cfg.buildtarget.extension = ".lib"
			elseif cfg.kind == "SharedLib" then
				cfg.buildtarget.extension = ".dll"
			end
			
		end
		
		oldfn(cfg) -- Call the original function with the new arguments
	
	end)
	
--
-- Extend link
--

	-- Xbox 360 doesn't support things like EditAndContinue so just set the appropriate subset
	premake.override(vc2010, "debugInformationFormat", function(oldfn, cfg)
	
		if cfg.system == premake.XBOX360 then		
		
			if (cfg.symbols ~= p.OFF) and (cfg.symbols ~= p.DEFAULT) then
			
				if cfg.debugformat == "c7" then
					value = "OldStyle"
				else
					value = "ProgramDatabase"
				end

				vc2010.element("DebugInformationFormat", nil, value)
				
			end
			
		else
			oldfn(cfg)
		end
	end)
	
	-- Skip resource compile
	premake.override(vc2010, "resourceCompile", function(oldfn, cfg)	
		if cfg.system ~= premake.XBOX360 then
			oldfn(cfg)
		end
	end)
	
	-- Skip subsystem
	premake.override(vc2010, "subSystem", function(oldfn, cfg)	
		if cfg.system ~= premake.XBOX360 then
			oldfn(cfg)
		end
	end)

--
-- Extend Tools (applies to vs200x only)
--
	
	premake.override(vc200x.elements, "tools", function(oldfn, cfg)
	
		if cfg.system == premake.XBOX360 then
			if vstudio.isMakefile(cfg) and not cfg.fake then
				return { vc200x.VCNMakeTool }
			else
				return {
					-- Use a subset of the common set of tools
					vc200x.VCPreBuildEventTool,
					vc200x.VCCustomBuildTool,
					vc200x.VCXMLDataGeneratorTool,
					vc200x.VCWebServiceProxyGeneratorTool,
					vc200x.VCMIDLTool,
					vc200x.VCCLCompilerTool,
					vc200x.VCManagedResourceCompilerTool,
					vc200x.VCResourceCompilerTool,
					vc200x.VCPreLinkEventTool,
					vc200x.VCLinkerTool,
					vc200x.VCALinkTool,
					vc200x.VCBscMakeTool,
					vc200x.VCPostBuildEventTool,
					vc200x.DebuggerTool,

					-- 360 specific
					xbox360.VCX360ImageTool,
					xbox360.VCX360DeploymentTool,
				}
			end
		else
			return oldfn(cfg)
		end
	end)

	xbox360.VCX360ImageTool = function(cfg)
		return {
			vc200x.additionalImageOptions,
			vc200x.outputFileName,
		}
	end

	function xbox360.VCX360ImageTool(cfg)
		vc200x.VCTool("VCX360ImageTool", cfg)
	end

	xbox360.VCX360DeploymentTool = function(cfg)
		return {
			vc200x.deploymentType,
			vc200x.additionalDeploymentOptions,
		}
	end

	function xbox360.VCX360DeploymentTool(cfg)
		vc200x.VCTool("VCX360DeploymentTool", cfg)
	end
	
	premake.override(vc200x, "VCCLCompilerToolName", function(oldfn, cfg)	
		local prjcfg, filecfg = p.config.normalize(cfg)
		if prjcfg and prjcfg.system == premake.XBOX360 then	
			if filecfg and p.fileconfig.hasCustomBuildRule(filecfg) then
				return "VCCustomBuildTool"
			else
				return "VCCLX360CompilerTool"
			end
		else
			return oldfn(cfg)
		end			
	end)
	
	premake.override(vc200x, "VCLinkerToolName", function(oldfn, cfg)
		if cfg.system == p.XBOX360 then	
			if cfg.kind == p.STATICLIB then
				return "VCLibrarianTool"
			else
				return "VCX360LinkerTool"
			end
		else
			return oldfn(cfg)
		end
	end)
