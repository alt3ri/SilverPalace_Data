local Logger = require("Global.Common.Logger")
local s_BW_LSR_LiquidSilverRadar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LiquidSilverRadarType_Monster = 1
local LiquidSilverRadarType_Collecting = 2

function s_BW_LSR_LiquidSilverRadar:OnConstruct(waitingList)
end

function s_BW_LSR_LiquidSilverRadar:OnInitialize(waitingList)
  local NPCModule = self:GetOtherSubModule("NPCFlow")
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  self.CollectionModule = self:GetOtherSubModule("CollectionObjectSystem")
  self.RoleManager = self:GetOtherSubModule("RoleManager")
  self.RadarDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RadarConfigTable)
  self.InteractingSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  self.Timer = 0
  self.NpcCurLevel = 0
  self.CollectionCurLevel = 0
  self.NpcRotation = 0
  self.CollectionRotation = 0
  self.NearestCollectionId = 0
end

function s_BW_LSR_LiquidSilverRadar:OnActive()
end

local function atan2(y, x)
  if x > 0 then
    return math.atan(y / x)
  elseif x < 0 then
    return math.atan(y / x) + math.pi
  elseif y > 0 then
    return math.pi / 2
  elseif y < 0 then
    return -math.pi / 2
  else
    return 0
  end
end

local function vectorToAngle(x, y)
  local radians = atan2(y, x)
  local degrees = radians * 180 / math.pi
  if degrees < 0 then
    degrees = degrees + 360
  end
  return degrees
end

local function getLength(x, y, z)
  return math.sqrt(x * x + y * y + z * z)
end

local function clamp(min, max, x)
  return math.max(math.min(x, max), min)
end

function s_BW_LSR_LiquidSilverRadar:GetMonsterCurLevel(distance)
  return self:GetRadarLevelByID(LiquidSilverRadarType_Monster, distance)
end

function s_BW_LSR_LiquidSilverRadar:GetCollectingCurLevel(distance)
  return self:GetRadarLevelByID(LiquidSilverRadarType_Collecting, distance)
end

function s_BW_LSR_LiquidSilverRadar:GetRadarLevelByID(radarID, distance)
  local radarData = self.RadarDataTable[radarID]
  if nil == radarData then
    return 0
  end
  local percent = (radarData.Range - distance) / radarData.Range
  if percent > 0 and percent <= radarData.SwitchLevel1Percent then
    return 0
  elseif percent > radarData.SwitchLevel1Percent and percent <= radarData.SwitchLevel2Percent then
    return 1
  elseif distance < radarData.FindedRage then
    return 3
  elseif percent > radarData.SwitchLevel2Percent then
    return 2
  else
    return 0
  end
end

function s_BW_LSR_LiquidSilverRadar:OnCoreTick(DeltaTime)
  local SM = self.ParentSubModule
  if SM and SM.bLSR_TickEnable == false then
    return
  end
  if not _SP.SystemFunctionController:IsGroupActive("MainHUD_BigWorld") and not _SP.SystemFunctionController:IsGroupActive("MainHUD_EncounterBattle") then
    return
  end
  local parentSubModule = self.ParentSubModule
  if nil ~= parentSubModule and (parentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.UIOpen) or parentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.EnterBattle)) then
    return
  end
  local npcDistance, npcRotation = self:GetNpcDistanceAndRotation()
  local npcCurLevel = self:GetMonsterCurLevel(npcDistance)
  local collectionDistance, collectionRotation = self:GetCollectionDistanceAndRotation()
  local collectionCurLevel = self:GetCollectingCurLevel(collectionDistance)
  self.NpcRotation = npcRotation
  self.CollectionRotation = collectionRotation
  self.ParentSubModule.UpdateMonsterOrientation:ExecuteIfBind(npcRotation, self.NpcCurLevel, npcCurLevel)
  self.NpcCurLevel = npcCurLevel
  self.ParentSubModule.UpdateCollectingOrientation:ExecuteIfBind(collectionRotation, self.CollectionCurLevel, collectionCurLevel)
  self.CollectionCurLevel = collectionCurLevel
end

function s_BW_LSR_LiquidSilverRadar:GetNpcDistanceAndRotation()
  local distance = 100000
  local rotation = 0
  if self.NPCFlowManager then
    local npc, x, y, z = self.NPCFlowManager:GetClosestWolfNPC()
    distance = getLength(x, y, z)
    rotation = vectorToAngle(x, y)
  end
  if 0 == distance then
    distance = 100000
  end
  return distance, rotation
end

function s_BW_LSR_LiquidSilverRadar:GetCollectionDistanceAndRotation()
  local distance = 100000
  local rotation = 0
  local CollectId = 0
  if self.CollectionModule then
    CollectId, distance = self.CollectionModule:GetNearestRadarObjInfo()
    CollectId = CollectId or 0
    distance = distance or 100000
    if CollectId > 0 then
      if CollectId ~= self.NearestCollectionId then
        self:OnNearestCollectionChange(CollectId)
      end
      rotation = self.InteractingSubModule:GetInteractingObjectAngleToPlayer(CollectId) * -1 + 360
    end
  end
  if 0 == distance then
    distance = 100000
  end
  return distance, rotation
end

function s_BW_LSR_LiquidSilverRadar:OnNearestCollectionChange(CollectId)
  if self.NearestCollectionId > 0 then
    self.InteractingSubModule:SetNeedTickDistanceToPlayer(self.NearestCollectionId, false)
  end
  self.NearestCollectionId = CollectId
  self.InteractingSubModule:SetNeedTickDistanceToPlayer(CollectId, true)
end

function s_BW_LSR_LiquidSilverRadar:OnClear(waitingList)
end

function s_BW_LSR_LiquidSilverRadar:OnUnInitialize()
end

return s_BW_LSR_LiquidSilverRadar
