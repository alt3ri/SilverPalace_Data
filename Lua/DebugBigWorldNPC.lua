local DebugBigWorldNPC = {}
local ModelName = "BigWorldNPCSystem"

function DebugBigWorldNPC:GetManager()
  local Manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UBigWorldNPCManagerSystem.StaticClass())
  if nil == Manager then
    _SP.Logger.LogWarn("DebugBigWorldNPC: UBigWorldNPCManagerSystem is nil")
    return nil
  end
  return Manager
end

function DebugBigWorldNPC:InitWidgetsData()
  self.Handles = {}
  local AppearanceIDCombobox = {
    type = "combobox",
    elements = {},
    searchbox = true
  }
  local ConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigWorldNPCManagerConfig, "SystemConfigPath")
  local ConfigHandle = _SP.LoadManager:SyncLoadAsset(ConfigPath, "GM")
  local Config = _SP.LoadManager:GetLoadedAsset(ConfigHandle)
  if Config and Config.SystemConfigDataTable then
    local RowNames = UE.UDataTableFunctionLibrary.GetDataTableRowNames(Config.SystemConfigDataTable, nil):ToTable()
    for _, RowName in ipairs(RowNames) do
      local RowStruct = Config.SystemConfigDataTable.RowStruct()
      local Row = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(Config.SystemConfigDataTable, RowName, RowStruct)
      if Row then
        AppearanceIDCombobox.elements[#AppearanceIDCombobox.elements + 1] = string.format("%s|%s|%s", tostring(RowStruct.AvatarTypeID), tostring(RowStruct.Description), tostring(RowStruct.SPActorType))
      end
    end
  end
  local SpawnTable = {
    ModelName,
    "\229\188\130\230\173\165\229\136\155\229\187\186NPC",
    self,
    self.AsyncCreateNPC,
    {AppearanceIDCombobox}
  }
  local RefreshTable = {
    ModelName,
    "\229\136\183\230\150\176Vehicle Handle",
    self,
    self.RefreshHandle,
    {}
  }
  self.VehicleHandleInput = {
    type = "combobox",
    elements = self.Handles,
    searchbox = true
  }
  self:RefreshHandle()
  local CustomMoveParamTable = {
    ModelName,
    "\229\186\148\231\148\168\232\135\170\229\174\154\228\185\137\229\143\130\230\149\176",
    self,
    self.ApplyCustomMoveParam,
    {
      self.VehicleHandleInput,
      {
        type = "input",
        hinttext = "Speed",
        elements = {},
        value = "600"
      },
      {
        type = "input",
        hinttext = "Acceleration",
        elements = {},
        value = "0"
      },
      {
        type = "input",
        hinttext = "TurnAngle",
        elements = {},
        value = "0"
      },
      {
        type = "input",
        hinttext = "SpeedLimit",
        elements = {},
        value = "1200"
      },
      {
        type = "input",
        hinttext = "RoadCurvature cm^-1",
        elements = {},
        value = "0"
      }
    }
  }
  local VehicleActions = {
    {
      "\229\137\141\232\191\155",
      self.VehicleForward
    },
    {
      "\229\128\146\232\189\166",
      self.VehicleReverse
    },
    {
      "\229\129\156\230\173\162",
      self.VehicleStop
    },
    {
      "\229\183\166\232\189\172",
      self.VehicleTurnLeft
    },
    {
      "\229\155\158\230\173\163",
      self.VehicleStraight
    },
    {
      "\229\143\179\232\189\172",
      self.VehicleTurnRight
    },
    {
      "\229\138\160\233\128\159\230\138\172\229\164\180",
      self.VehicleAccelerate
    },
    {
      "\229\140\128\233\128\159\230\129\162\229\164\141",
      self.VehicleCruise
    },
    {
      "\229\136\185\232\189\166\231\130\185\229\164\180",
      self.VehicleBrake
    },
    {
      "\229\183\161\232\136\170\229\183\166\232\189\172",
      self.VehicleCruiseLeft
    },
    {
      "\229\183\161\232\136\170\229\143\179\232\189\172",
      self.VehicleCruiseRight
    },
    {
      "Near",
      self.SetVehicleNear
    },
    {
      "Mid",
      self.SetVehicleMid
    },
    {
      "Far",
      self.SetVehicleFar
    },
    {
      "\233\135\141\231\189\174\232\161\168\231\142\176",
      self.ResetVehiclePresentation
    },
    {
      "\233\148\128\230\175\129\232\189\166\232\190\134",
      self.DestroyVehicle
    },
    {
      "\228\184\138\228\184\139\229\157\161\230\137\171\230\143\143(\229\188\128\229\133\179)",
      self.ToggleVehicleCurvatureSweep
    }
  }
  self.SlopeSweepEnabled = false
  for _, Action in ipairs(VehicleActions) do
    local ActionTable = {
      ModelName,
      Action[1],
      self,
      Action[2],
      {
        self.VehicleHandleInput
      }
    }
  end
  self.HitSpeedInput = {
    type = "input",
    hinttext = "\230\146\158\229\135\187\233\128\159\229\186\166 cm/s",
    elements = {},
    value = "1000"
  }
  local VehicleHitTable = {
    ModelName,
    "\232\167\166\229\143\145\230\146\158\229\135\187",
    self,
    self.TriggerVehicleHit,
    {
      self.VehicleHandleInput,
      self.HitSpeedInput
    }
  }
  local DebugEnableInput = {
    type = "input",
    hinttext = "0 or 1",
    elements = {},
    value = "1"
  }
  local DebugTable = {
    ModelName,
    "\229\188\128\229\144\175\229\133\168\233\135\143LOG",
    self,
    self.ToggleDebug,
    {DebugEnableInput}
  }
  self.EnvStateInput = {
    type = "combobox",
    elements = {
      "0|\231\153\189\229\164\169",
      "1|\229\164\156\230\153\154",
      "2|\233\155\168\229\164\169"
    },
    searchbox = true
  }
  self.MotionStateInput = {
    type = "combobox",
    elements = {"0|\232\161\140\233\169\182", "1|\229\136\182\229\138\168"},
    searchbox = true
  }
  local LightStateTable = {
    ModelName,
    "\229\186\148\231\148\168\232\189\166\231\129\175\231\138\182\230\128\129",
    self,
    self.ApplyVehicleLightState,
    {
      self.VehicleHandleInput,
      self.EnvStateInput,
      self.MotionStateInput
    }
  }
  local LampSlotCountTable = {
    ModelName,
    "\231\129\175\228\189\141\229\145\189\228\184\173\230\167\189\230\149\176",
    self,
    self.VehicleLampSlotCount,
    {
      self.VehicleHandleInput
    }
  }
  self.ColorIndexInput = {
    type = "combobox",
    elements = self:GetVehicleColorList(),
    searchbox = true
  }
  local VehicleColorTable = {
    ModelName,
    "\229\186\148\231\148\168\232\189\166\232\137\178",
    self,
    self.ApplyVehicleColor,
    {
      self.VehicleHandleInput,
      self.ColorIndexInput
    }
  }
  self.PlateIdInput = self:MakePlateIdInput()
  local VehiclePlateTable = {
    ModelName,
    "\229\186\148\231\148\168\232\189\166\231\137\140",
    self,
    self.ApplyVehiclePlate,
    {
      self.VehicleHandleInput,
      self.PlateIdInput
    }
  }
  local VehiclePlateComponentCountTable = {
    ModelName,
    "\232\189\166\231\137\140\231\187\132\228\187\182\230\149\176",
    self,
    self.VehiclePlateComponentCount,
    {
      self.VehicleHandleInput
    }
  }
  self.PatrolHandles = {}
  self.PatrolHandleInput = {
    type = "combobox",
    elements = self.PatrolHandles,
    searchbox = true
  }
  local RefreshPatrolTable = {
    ModelName,
    "\229\136\183\230\150\176Patrol Handle",
    self,
    self.RefreshPatrolHandle,
    {}
  }
  local PatrolStateCombobox = {
    type = "combobox",
    elements = self:GetPatrolNPCStateList(),
    searchbox = true
  }
  local TimeOffsetInput = {
    type = "input",
    hinttext = "TimeOffset",
    elements = {},
    value = "0"
  }
  local SetAnimStateTable = {
    ModelName,
    "Patrol SetNPCAnimState",
    self,
    self.SetPatrolNPCAnimState,
    {
      self.PatrolHandleInput,
      PatrolStateCombobox,
      TimeOffsetInput
    }
  }
  local DestroyPatrolTable = {
    ModelName,
    "\233\148\128\230\175\129Patrol",
    self,
    self.DestroyPatrol,
    {
      self.PatrolHandleInput
    }
  }
  local ForceDestroyPatrolTable = {
    ModelName,
    "\229\188\186\229\136\182\233\148\128\230\175\129Patrol",
    self,
    self.ForceDestroyPatrol,
    {
      self.PatrolHandleInput
    }
  }
  local MemoryStatsTable = {
    ModelName,
    "Patrol\229\134\133\229\173\152\231\187\159\232\174\161",
    self,
    self.PatrolMemoryStats,
    {}
  }
  local AngleToRightInput = {
    type = "input",
    hinttext = "AngleToRight(\229\186\166)",
    elements = {},
    value = "0"
  }
  local SetForcedAngleTable = {
    ModelName,
    "Patrol\229\188\186\229\136\182\232\167\146\229\186\166",
    self,
    self.SetPatrolForcedAngle,
    {
      self.PatrolHandleInput,
      AngleToRightInput
    }
  }
  self:RefreshPatrolHandle()
end

function DebugBigWorldNPC:RefreshHandle()
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local Handles = Manager:DEBUG_GetVehicleInstIDs():ToTable()
  self.Handles = {}
  for _, InstID in ipairs(Handles) do
    self.Handles[#self.Handles + 1] = tostring(InstID)
  end
  local Titles = {
    "\229\186\148\231\148\168\232\135\170\229\174\154\228\185\137\229\143\130\230\149\176",
    "\229\137\141\232\191\155",
    "\229\128\146\232\189\166",
    "\229\129\156\230\173\162",
    "\229\183\166\232\189\172",
    "\229\155\158\230\173\163",
    "\229\143\179\232\189\172",
    "\229\138\160\233\128\159\230\138\172\229\164\180",
    "\229\140\128\233\128\159\230\129\162\229\164\141",
    "\229\136\185\232\189\166\231\130\185\229\164\180",
    "\229\183\161\232\136\170\229\183\166\232\189\172",
    "\229\183\161\232\136\170\229\143\179\232\189\172",
    "Near",
    "Mid",
    "Far",
    "\233\135\141\231\189\174\232\161\168\231\142\176",
    "\233\148\128\230\175\129\232\189\166\232\190\134",
    "\228\184\138\228\184\139\229\157\161\230\137\171\230\143\143(\229\188\128\229\133\179)",
    "\232\167\166\229\143\145\230\146\158\229\135\187",
    "\229\186\148\231\148\168\232\189\166\231\129\175\231\138\182\230\128\129",
    "\231\129\175\228\189\141\229\145\189\228\184\173\230\167\189\230\149\176",
    "\229\186\148\231\148\168\232\189\166\232\137\178",
    "\229\186\148\231\148\168\232\189\166\231\137\140",
    "\232\189\166\231\137\140\231\187\132\228\187\182\230\149\176"
  }
  for _, Title in ipairs(Titles) do
    local EditTable = {
      ModelName,
      Title,
      {
        {
          index = 1,
          elements = self.Handles
        }
      }
    }
  end
end

function DebugBigWorldNPC:AsyncCreateNPC(AppearanceID)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManager then
    _SP.Logger.LogWarn("DebugBigWorldNPC: RoleManager is nil")
    return
  end
  local X, Y, Z = RoleManager:GetCurrentCharacterFeetLocation()
  local SelectedAppearanceID = string.match(tostring(AppearanceID), "^([^|]+)")
  local Location = UE.FVector(X, Y, Z)
  local InstanceID = Manager:DEBUG_AsyncCreateNPC(tonumber(SelectedAppearanceID), Location)
  if InstanceID and InstanceID > 0 then
    self:RefreshHandle()
  end
  _SP.Logger.Log(string.format("DebugBigWorldNPC:AsyncCreateNPC AppearanceID=%s InstanceID=%s Location=(%s,%s,%s)", tostring(SelectedAppearanceID), tostring(InstanceID), tostring(X), tostring(Y), tostring(Z)))
end

function DebugBigWorldNPC:SetVehicleMoveParam(InstID, Speed, Acceleration, TurnAngle, SpeedLimit, RoadCurvature)
  local Manager = self:GetManager()
  if Manager then
    Manager:DEBUG_SetVehicleMoveParam(tonumber(InstID), Speed, Acceleration, TurnAngle, SpeedLimit, RoadCurvature)
  end
end

function DebugBigWorldNPC:VehicleForward(InstID)
  self:SetVehicleMoveParam(InstID, 600, 0, 0, 1200, 0)
end

function DebugBigWorldNPC:VehicleReverse(InstID)
  self:SetVehicleMoveParam(InstID, -600, 0, 0, 1200, 0)
end

function DebugBigWorldNPC:VehicleStop(InstID)
  self:SetVehicleMoveParam(InstID, 0, 0, 0, 1200, 0)
end

function DebugBigWorldNPC:VehicleTurnLeft(InstID)
  self:SetVehicleMoveParam(InstID, 600, 0, 30, 1200, 0)
end

function DebugBigWorldNPC:VehicleStraight(InstID)
  self:SetVehicleMoveParam(InstID, 600, 0, 0, 1200, 0)
end

function DebugBigWorldNPC:VehicleTurnRight(InstID)
  self:SetVehicleMoveParam(InstID, 600, 0, -30, 1200, 0)
end

function DebugBigWorldNPC:VehicleAccelerate(InstID)
  self:SetVehicleMoveParam(InstID, 600, 500, 0, 1200, 0)
end

function DebugBigWorldNPC:VehicleCruise(InstID)
  self:SetVehicleMoveParam(InstID, 600, 0, 0, 1200, 0)
end

function DebugBigWorldNPC:VehicleBrake(InstID)
  self:SetVehicleMoveParam(InstID, 600, -500, 0, 1200, 0)
end

function DebugBigWorldNPC:VehicleCruiseLeft(InstID)
  self:SetVehicleMoveParam(InstID, 900, 0, 35, 1200, 0)
end

function DebugBigWorldNPC:VehicleCruiseRight(InstID)
  self:SetVehicleMoveParam(InstID, 900, 0, -35, 1200, 0)
end

function DebugBigWorldNPC:ToggleVehicleCurvatureSweep(InstID)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  self.SlopeSweepEnabled = not self.SlopeSweepEnabled
  local Applied = Manager:DEBUG_SetVehicleCurvatureSweep(tonumber(InstID), self.SlopeSweepEnabled)
  _SP.Logger.Log(string.format("DebugBigWorldNPC:ToggleVehicleCurvatureSweep InstID=%s Enabled=%s Applied=%s (Applied=false \232\161\168\231\164\186\231\155\174\230\160\135\233\157\158 Active VehicleNPC)", tostring(InstID), tostring(self.SlopeSweepEnabled), tostring(Applied)))
end

function DebugBigWorldNPC:ApplyCustomMoveParam(InstID, Speed, Acceleration, TurnAngle, SpeedLimit, RoadCurvature)
  self:SetVehicleMoveParam(InstID, tonumber(Speed), tonumber(Acceleration), tonumber(TurnAngle), tonumber(SpeedLimit), tonumber(RoadCurvature))
end

function DebugBigWorldNPC:SetVehicleLOD(InstID, LOD)
  local Manager = self:GetManager()
  if Manager then
    Manager:DEBUG_SetVehicleLOD(tonumber(InstID), LOD)
  end
end

function DebugBigWorldNPC:SetVehicleNear(InstID)
  self:SetVehicleLOD(InstID, 0)
end

function DebugBigWorldNPC:SetVehicleMid(InstID)
  self:SetVehicleLOD(InstID, 1)
end

function DebugBigWorldNPC:SetVehicleFar(InstID)
  self:SetVehicleLOD(InstID, 2)
end

function DebugBigWorldNPC:ResetVehiclePresentation(InstID)
  local Manager = self:GetManager()
  if Manager then
    Manager:DEBUG_ResetVehiclePresentation(tonumber(InstID))
  end
end

function DebugBigWorldNPC:DestroyVehicle(InstID)
  local Manager = self:GetManager()
  if Manager then
    Manager:DEBUG_DestroyVehicle(tonumber(InstID))
    self:RefreshHandle()
  end
end

function DebugBigWorldNPC:TriggerVehicleHit(InstID, Speed)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local SpeedMagnitude = tonumber(Speed)
  if nil == SpeedMagnitude then
    _SP.Logger.LogWarn("DebugBigWorldNPC:TriggerVehicleHit \232\175\183\229\133\136\229\161\171\229\134\153\230\146\158\229\135\187\233\128\159\229\186\166")
    return
  end
  local Applied = Manager:DEBUG_TriggerVehicleHit(tonumber(InstID), SpeedMagnitude)
  _SP.Logger.Log(string.format("DebugBigWorldNPC:TriggerVehicleHit InstID=%s Speed=%s Applied=%s (Applied=false \232\161\168\231\164\186\231\155\174\230\160\135\233\157\158 Active VehicleNPC \230\136\150\230\146\158\229\135\187\233\128\159\229\186\166\233\157\158\230\173\163)", tostring(InstID), tostring(SpeedMagnitude), tostring(Applied)))
end

function DebugBigWorldNPC:ParseComboboxIndex(Value)
  if nil == Value then
    return nil
  end
  local Index = string.match(tostring(Value), "^([^|]+)")
  return Index and tonumber(Index) or nil
end

function DebugBigWorldNPC:ApplyVehicleLightState(InstID, EnvState, MotionState)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local EnvIndex = self:ParseComboboxIndex(EnvState)
  local MotionIndex = self:ParseComboboxIndex(MotionState)
  if nil == EnvIndex or nil == MotionIndex then
    _SP.Logger.LogWarn("DebugBigWorldNPC:ApplyVehicleLightState \232\175\183\229\133\136\233\128\137\230\139\169\231\142\175\229\162\131\231\138\182\230\128\129\228\184\142\231\167\187\229\138\168\231\138\182\230\128\129")
    return
  end
  local Applied = Manager:DEBUG_SetVehicleLightState(tonumber(InstID), EnvIndex, MotionIndex)
  _SP.Logger.Log(string.format("DebugBigWorldNPC:ApplyVehicleLightState InstID=%s Env=%s Motion=%s Applied=%s", tostring(InstID), tostring(EnvState), tostring(MotionState), tostring(Applied)))
end

function DebugBigWorldNPC:VehicleLampSlotCount(InstID)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local Count = Manager:DEBUG_GetVehicleLampSlotCount(tonumber(InstID))
  _SP.Logger.Log(string.format("DebugBigWorldNPC:VehicleLampSlotCount InstID=%s Count=%s (0 \232\161\168\231\164\186\230\151\160\230\157\144\232\180\168\229\174\158\228\190\139\229\144\141\229\140\133\229\144\171\233\133\141\231\189\174\229\133\179\233\148\174\229\173\151)", tostring(InstID), tostring(Count)))
end

function DebugBigWorldNPC:GetVehicleColorList()
  local Manager = self:GetManager()
  if nil == Manager then
    return {}
  end
  local ColorCount = Manager:GetVehicleColorCount()
  local Elements = {}
  for Index = 0, ColorCount - 1 do
    Elements[#Elements + 1] = string.format("%d|\232\189\166\232\137\178 %d", Index, Index)
  end
  return Elements
end

function DebugBigWorldNPC:ApplyVehicleColor(InstID, ColorIndex)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local Index = self:ParseComboboxIndex(ColorIndex)
  if nil == Index then
    _SP.Logger.LogWarn("DebugBigWorldNPC:ApplyVehicleColor \232\175\183\229\133\136\233\128\137\230\139\169\232\189\166\232\137\178")
    return
  end
  local Applied = Manager:DEBUG_SetVehicleColor(tonumber(InstID), Index)
  _SP.Logger.Log(string.format("DebugBigWorldNPC:ApplyVehicleColor InstID=%s Index=%s Applied=%s", tostring(InstID), tostring(Index), tostring(Applied)))
end

function DebugBigWorldNPC:MakePlateIdInput()
  local Manager = self:GetManager()
  local PlateCount = Manager and Manager:GetVehiclePlateCount() or 0
  if PlateCount <= 0 then
    return {
      type = "input",
      hinttext = "PlateId",
      elements = {},
      value = "0"
    }
  end
  local Elements = {}
  for Index = 0, PlateCount - 1 do
    Elements[#Elements + 1] = 0 == Index and "0|\231\169\186\231\153\189\231\137\140" or string.format("%d|\232\189\166\231\137\140 %d", Index, Index)
  end
  return {
    type = "combobox",
    elements = Elements,
    searchbox = true
  }
end

function DebugBigWorldNPC:ApplyVehiclePlate(InstID, PlateId)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local Value = self:ParseComboboxIndex(PlateId)
  if nil == Value then
    _SP.Logger.LogWarn("DebugBigWorldNPC:ApplyVehiclePlate \232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\229\161\171\229\134\153\231\137\140\229\143\183")
    return
  end
  local Applied = Manager:DEBUG_SetVehiclePlate(tonumber(InstID), Value)
  _SP.Logger.Log(string.format("DebugBigWorldNPC:ApplyVehiclePlate InstID=%s PlateId=%s Applied=%s", tostring(InstID), tostring(Value), tostring(Applied)))
end

function DebugBigWorldNPC:VehiclePlateComponentCount(InstID)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local Report = Manager:DEBUG_GetVehiclePlateComponentCount(tonumber(InstID))
  _SP.Logger.Log(string.format("DebugBigWorldNPC:VehiclePlateComponentCount InstID=%s %s (PlateComponents=0 \232\161\168\231\164\186\230\156\170\233\133\141\231\189\174\232\189\166\231\137\140\233\131\168\228\187\182)", tostring(InstID), tostring(Report)))
end

function DebugBigWorldNPC:ToggleDebug(Value)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  Manager:SetDebugEnable("1" == Value)
end

function DebugBigWorldNPC:GetPatrolNPCStateList()
  local Manager = self:GetManager()
  if nil == Manager then
    return {}
  end
  return Manager:DEBUG_GetPatrolNPCStateList():ToTable()
end

function DebugBigWorldNPC:RefreshPatrolHandle()
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local Handles = Manager:DEBUG_GetPatrolInstIDs():ToTable()
  self.PatrolHandles = {}
  for _, InstID in ipairs(Handles) do
    self.PatrolHandles[#self.PatrolHandles + 1] = tostring(InstID)
  end
  local Titles = {
    "Patrol SetNPCAnimState",
    "\233\148\128\230\175\129Patrol",
    "\229\188\186\229\136\182\233\148\128\230\175\129Patrol",
    "Patrol\229\188\186\229\136\182\232\167\146\229\186\166"
  }
  for _, Title in ipairs(Titles) do
    local EditTable = {
      ModelName,
      Title,
      {
        {
          index = 1,
          elements = self.PatrolHandles
        }
      }
    }
  end
end

function DebugBigWorldNPC:SetPatrolNPCAnimState(InstID, StateValue, TimeOffset)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  Manager:DEBUG_SetPatrolNPCAnimState(tonumber(InstID), tonumber(StateValue), tonumber(TimeOffset))
end

function DebugBigWorldNPC:DestroyPatrol(InstID)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  Manager:DestroyNPC(tonumber(InstID))
  self:RefreshPatrolHandle()
end

function DebugBigWorldNPC:ForceDestroyPatrol(InstID)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  Manager:DEBUG_ForceDestroyPatrol(tonumber(InstID))
  self:RefreshPatrolHandle()
end

function DebugBigWorldNPC:PatrolMemoryStats()
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  local Report = Manager:DEBUG_GetPatrolNPCMemoryStats()
  if nil ~= Report and "" ~= Report then
    _SP.Logger.Log(tostring(Report))
  end
end

function DebugBigWorldNPC:SetPatrolForcedAngle(InstID, AngleToRight)
  local Manager = self:GetManager()
  if nil == Manager then
    return
  end
  Manager:DEBUG_SetPatrolForcedAngle(tonumber(InstID), tonumber(AngleToRight))
end

return DebugBigWorldNPC
