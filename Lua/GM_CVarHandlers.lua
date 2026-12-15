local function ExecCVar(cmd)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), cmd)
  
  _SP.Logger.Log("[GMCVar] " .. cmd)
end

local function ApplyCVarList(presetName, cvars)
  _SP.Logger.Log(string.format("[GMCVar] Apply preset: %s (%d cmds)", presetName, #cvars))
  for _, cmd in ipairs(cvars) do
    ExecCVar(cmd)
  end
end

return function(GMSystem)
  function GMSystem:GMCVar_ApplyPresetLow()
    ApplyCVarList("\231\167\187\229\138\168\231\171\175\228\189\142\231\148\187\232\180\168", {
      "r.ScreenPercentage 100",
      
      "r.VSync 0",
      "t.MaxFPS 60",
      "r.ProbeGI.Enabled 1",
      "r.Shadow.CSMTileCaching.IgnoreDynamicFromCascade 1",
      "r.Shadow.CSMScissorOptim 0",
      "r.Shadow.CSMTileCaching.ForceSingleCascade 0",
      "r.Shadow.CSMCaching 1",
      "r.MobileContentScaleFactor 1.83",
      "r.LightShaftQuality 0",
      "r.DetailMode 0",
      "r.Mobile.EnableGPUIradianceVolume 1",
      "sg.AntiAliasingQuality 0",
      "sg.ShadowQuality 1",
      "sg.GlobalIlluminationQuality 0",
      "sg.ReflectionQuality 0",
      "sg.ViewDistanceQuality 0",
      "sg.PostProcessQuality 0",
      "sg.TextureQuality 0",
      "sg.EffectsQuality 0",
      "sg.FoliageQuality 0",
      "sg.LandscapeQuality 0"
    })
  end
  
  function GMSystem:GMCVar_ApplyPresetMedium()
    ApplyCVarList("\231\167\187\229\138\168\231\171\175\228\184\173\231\148\187\232\180\168", {
      "r.ScreenPercentage 100",
      "r.VSync 0",
      "t.MaxFPS 60",
      "r.ProbeGI.Enabled 1",
      "r.Shadow.CSMTileCaching.IgnoreDynamicFromCascade 1",
      "r.Shadow.CSMScissorOptim 0",
      "r.Shadow.CSMTileCaching.ForceSingleCascade 0",
      "r.Shadow.CSMCaching 1",
      "r.MobileContentScaleFactor 1.83",
      "r.LightShaftQuality 0",
      "r.DetailMode 0",
      "r.Mobile.EnableGPUIradianceVolume 1",
      "sg.AntiAliasingQuality 1",
      "sg.ShadowQuality 1",
      "sg.GlobalIlluminationQuality 1",
      "sg.ReflectionQuality 1",
      "sg.ViewDistanceQuality 1",
      "sg.PostProcessQuality 1",
      "sg.TextureQuality 1",
      "sg.EffectsQuality 1",
      "sg.FoliageQuality 1",
      "sg.LandscapeQuality 1"
    })
  end
  
  function GMSystem:GMCVar_ApplyPresetHigh()
    ApplyCVarList("\231\167\187\229\138\168\231\171\175\233\171\152\231\148\187\232\180\168", {
      "r.ScreenPercentage 100",
      "r.VSync 0",
      "t.MaxFPS 60",
      "r.ProbeGI.Enabled 1",
      "r.Shadow.CSMTileCaching.IgnoreDynamicFromCascade 1",
      "r.Shadow.CSMScissorOptim 0",
      "r.Shadow.CSMTileCaching.ForceSingleCascade 0",
      "r.Shadow.CSMCaching 1",
      "r.MobileContentScaleFactor 1.83",
      "r.LightShaftQuality 0",
      "r.DetailMode 0",
      "r.Mobile.EnableGPUIradianceVolume 1",
      "sg.AntiAliasingQuality 2",
      "sg.ShadowQuality 2",
      "sg.GlobalIlluminationQuality 2",
      "sg.ReflectionQuality 2",
      "sg.ViewDistanceQuality 2",
      "sg.PostProcessQuality 2",
      "sg.TextureQuality 2",
      "sg.EffectsQuality 2",
      "sg.FoliageQuality 2",
      "sg.LandscapeQuality 2"
    })
  end
  
  function GMSystem:GMCVar_ApplyPresetUltra()
    ApplyCVarList("\231\167\187\229\138\168\231\171\175\230\158\129\233\171\152\231\148\187\232\180\168", {
      "r.ScreenPercentage 100",
      "r.VSync 0",
      "t.MaxFPS 60",
      "r.ProbeGI.Enabled 1",
      "r.Shadow.CSMTileCaching.IgnoreDynamicFromCascade 1",
      "r.Shadow.CSMScissorOptim 0",
      "r.Shadow.CSMTileCaching.ForceSingleCascade 0",
      "r.Shadow.CSMCaching 1",
      "r.MobileContentScaleFactor 1.83",
      "r.LightShaftQuality 0",
      "r.DetailMode 0",
      "r.Mobile.EnableGPUIradianceVolume 1",
      "sg.AntiAliasingQuality 3",
      "sg.ShadowQuality 3",
      "sg.GlobalIlluminationQuality 3",
      "sg.ReflectionQuality 3",
      "sg.ViewDistanceQuality 3",
      "sg.PostProcessQuality 3",
      "sg.TextureQuality 3",
      "sg.EffectsQuality 3",
      "sg.FoliageQuality 3",
      "sg.LandscapeQuality 3"
    })
  end
  
  function GMSystem:GMCVar_TeleportBar()
    ApplyCVarList("\228\188\160\233\128\129\233\133\146\229\144\167", {
      "SPT.TP 152552.88 37819.49 32212.03 0.00 90.00 -0.00 0.00 90.00 0.00"
    })
  end
  
  function GMSystem:GMCVar_TeleportOffice()
    ApplyCVarList("\228\188\160\233\128\129\228\186\139\229\138\161\230\137\128", {
      "SPT.TP 135312.39 34120.95 32230.32 0.00 159.05 -0.00 3.09 147.09 0.00"
    })
  end
  
  function GMSystem:GMCVar_GetLocation()
    ApplyCVarList("\229\190\151\229\136\176\229\157\144\230\160\135", {
      "SPProfileTool.GetLocation"
    })
  end
  
  function GMSystem:GMCVar_UnlockCamera()
    ApplyCVarList("\232\167\163\233\148\129\233\149\156\229\164\180", {
      "SPProfileTool.UnlockCamera"
    })
  end
  
  function GMSystem:GMCVar_ShowHLOD()
    ApplyCVarList("\230\152\190\231\164\186HLOD", {
      "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=0 -range=0",
      "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=1 -range=5000000"
    })
  end
  
  function GMSystem:GMCVar_HideHLOD()
    ApplyCVarList("\229\133\179\233\151\173HLOD\230\152\190\231\164\186", {
      "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=0 -range=-1",
      "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=1 -range=-1"
    })
  end
  
  function GMSystem:GMCVar_SetCVar(Params)
    local Name = Params and Params[1]
    if not Name or "" == Name then
      _SP.Logger.LogWarn("[GMCVar] SetCVar: CVar \229\144\141\228\184\141\232\131\189\228\184\186\231\169\186")
      return
    end
    local Value = Params[2] or ""
    ExecCVar(string.format("%s %s", tostring(Name), tostring(Value)))
  end
  
  function GMSystem:GMCVar_ExecCommand(Params)
    local Cmd = Params and Params[1]
    if not Cmd or "" == Cmd then
      _SP.Logger.LogWarn("[GMCVar] ExecCommand: \229\145\189\228\187\164\228\184\141\232\131\189\228\184\186\231\169\186")
      return
    end
    ExecCVar(tostring(Cmd))
  end
  
  function GMSystem:GMCVar_SetMaxFPS(Params)
    local FPS = tonumber(Params and Params[1]) or 60
    ExecCVar("t.MaxFPS " .. FPS)
  end
  
  function GMSystem:GMCVar_SetScreenPercentage(Params)
    local Percent = tonumber(Params and Params[1]) or 100
    ExecCVar("r.ScreenPercentage " .. Percent)
  end
  
  function GMSystem:GMCVar_TeleportTo(Params)
    local Args = Params and Params[1]
    if not Args or "" == Args then
      Args = "152552.88 37819.49 32212.03 0.00 90.00 -0.00 0.00 90.00 0.00"
    end
    ExecCVar("SPT.TP " .. tostring(Args))
  end
  
  function GMSystem:GMCVar_BatchSetWPLoadingRange(Params)
    local LoadingRange = Params and Params[1]
    if not LoadingRange or "" == LoadingRange then
      _SP.Logger.LogWarn("[GMCVar] BatchSetWPLoadingRange: \229\143\130\230\149\1761(LoadingRange) \228\184\141\232\131\189\228\184\186\231\169\186")
      return
    end
    ExecCVar("wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=2 -range=" .. LoadingRange)
    ExecCVar("wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=1 -range=" .. LoadingRange)
    ExecCVar("wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=3 -range=" .. LoadingRange)
  end
end
