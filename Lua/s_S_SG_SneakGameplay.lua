local StoryConfig = require("Module/MainModule_Story/SM_S_Story/SMC_S_Story")
local s_S_SG_SneakGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_S_SG_SneakGameplay:OnConstruct()
  self.GameplayID = 0
  self.AlertValueMapping = {}
  self.FunctionTable = {
    Story_Sneak_AddAlertUI = self.AddAlertNavWidget,
    Story_Sneak_RemoveAlertUI = self.RemoveAlertNavWidget,
    Story_Sneak_FoundByEnemy = self.FoundByEnemy
  }
  self.bOpenFailedWidget = false
  self.bStopMoveCharacter = false
end

function s_S_SG_SneakGameplay:OnInitialize()
  self.PuzzleModule = self:GetOtherSubModule("PuzzleModule")
  self.PuzzleCustomEventHandle = self.PuzzleModule:RegisterPuzzleCustomEventBroadcast(self, self.OnPuzzleCustomEvent)
  self.UpdatePuzzleParameterValuesHandle = self.PuzzleModule:RegisterUpdateParameterValuesEvent(_SP.DataManager.DataEnumTypeConfig.EPuzzleParameterFunction.Sneak_Alert, self, self.OnUpdatePuzzleParameterValues)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
end

function s_S_SG_SneakGameplay:OnUnInitialize()
  if self.PuzzleCustomEventHandle then
    self.PuzzleModule:UnregisterPuzzleCustomEventBroadcast(self.PuzzleCustomEventHandle)
    self.PuzzleCustomEventHandle = nil
  end
  if self.UpdatePuzzleParameterValuesHandle then
    self.PuzzleModule:UnregisterUpdateParameterValuesEvent(_SP.DataManager.DataEnumTypeConfig.EPuzzleParameterFunction.Sneak_Alert, self.UpdatePuzzleParameterValuesHandle)
    self.UpdatePuzzleParameterValuesHandle = nil
  end
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  self.bStopMoveCharacter = false
end

function s_S_SG_SneakGameplay:OnActive(WaitingList)
end

function s_S_SG_SneakGameplay:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self.ParentSubModule.OwnerSystem:PauseCurrentPuzzle()
  elseif FromWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self.ParentSubModule.OwnerSystem:ResumeCurrentPuzzle()
  end
end

function s_S_SG_SneakGameplay:AddAlertNavWidget(EventParam, PuzzleInstance, InteractingObjectHandle)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogError("s_S_SG_SneakGameplay:SetNavPoint NavModule is nil")
    return
  else
    local NavParam = NavModule:GetNavParam()
    NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
    local Position = InteractingObjectHandle:GetInteractingObjectActorTransform().Translation
    NavParam.LocationX = Position.X
    NavParam.LocationY = Position.Y
    NavParam.LocationZ = Position.Z
    NavParam.bAutoExitNav = false
    NavParam.bTrackOnBorder = false
    NavParam.ConsumerID = InteractingObjectHandle.InteractingObjectInstanceID
    NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Interacting
    NavParam.ObjectSystemType = _SP.DataManager.DataEnumTypeConfig.NavObjectType.FunctionalNPC
    NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.StoryWarningTape, InteractingObjectHandle.InteractingObjectInstanceID, NavParam)
  end
end

function s_S_SG_SneakGameplay:RemoveAlertNavWidget(EventParam, PuzzleInstance, InteractingObjectHandle)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogError("s_S_SG_SneakGameplay:SetNavPoint NavModule is nil")
    return
  end
  NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.StoryWarningTape, InteractingObjectHandle.InteractingObjectInstanceID)
end

function s_S_SG_SneakGameplay:FoundByEnemy(EventParam, PuzzleInstance, InteractingObjectHandle)
  if self.bOpenFailedWidget == false then
    _SP.Logger.Log("s_S_SG_SneakGameplay:FoundByEnemy")
    self.bOpenFailedWidget = true
    self.ParentSubModule.OwnerSystem:SetState(StoryConfig.EStoryState.GameFailed)
    self.ParentSubModule.OwnerSystem:OpenFailedWidget()
    self.ParentSubModule.OwnerSystem:PauseCurrentPuzzle()
  end
end

function s_S_SG_SneakGameplay:QuitGameplay()
end

function s_S_SG_SneakGameplay:NotifyBattleEnd(BattleType, BattleResult)
  _SP.Logger.Log(string.format("s_S_SG_SneakGameplay:NotifyBattleEnd, BattleType:[%d],BattleResult:[%d]", BattleType, BattleResult))
end

function s_S_SG_SneakGameplay:GetBattleFailedText()
  local State = self.ParentSubModule.OwnerSystem.State
  if State == StoryConfig.EStoryState.GameFailed then
    return 1940100001, 1940100002
  elseif State == StoryConfig.EStoryState.BattleFailed then
    return 1940100007, 1940100008
  end
end

function s_S_SG_SneakGameplay:OnPuzzleCustomEvent(EventName, EventParam, PuzzleInstance, InteractingObjectHandle)
  local Function = self.FunctionTable[EventName]
  if Function then
    pcall(Function, self, EventParam, PuzzleInstance, InteractingObjectHandle)
  end
end

function s_S_SG_SneakGameplay:OnUpdatePuzzleParameterValues(UpdateParameterValues)
  for InstanceID, AlertValue in pairs(UpdateParameterValues) do
    self.AlertValueMapping[InstanceID] = AlertValue
    if AlertValue >= 100 and self.bStopMoveCharacter == false then
      self.bStopMoveCharacter = true
      _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.MoveCharacter, "SneakGameplayStopMoveCharacter")
    end
  end
end

function s_S_SG_SneakGameplay:GetAlertValue(InstanceID)
  return self.AlertValueMapping[InstanceID] or 0
end

return s_S_SG_SneakGameplay
