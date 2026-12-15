local s_CSM_LP_LanternPlaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function GetLanternAbility()
  return _SP.ModuleManager:GetSubModule("LanternAbility")
end

function s_CSM_LP_LanternPlaySystem:OnConstruct()
  self.CurrentInstanceList = {}
  self.CurrentActiveInstance = nil
  self.CurrentResult = nil
  self.OnLanternPlayEnd = _SP.DeclarationUtil.LuaDelegate()
  self.LanternPlayResultBroadcast = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FastTickHandle = nil
  self.bPause = false
end

function s_CSM_LP_LanternPlaySystem:OnInitialize()
end

function s_CSM_LP_LanternPlaySystem:OnClear()
  self.CurrentInstanceList = {}
  self.CurrentActiveInstance = nil
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
  end
  self.FastTickHandle = nil
end

function s_CSM_LP_LanternPlaySystem:OnUnInitialize()
  self.OnLanternPlayEnd:UnBind()
end

function s_CSM_LP_LanternPlaySystem:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  OutActivePrepareParams.PlayFadeIn = true
end

function s_CSM_LP_LanternPlaySystem:OnGameSystemActiveStart(Params)
  _SP.Logger.Log("s_CSM_LP_LanternPlaySystem:OnGameSystemActiveStart")
  local RealParams = Params[1]
  if not RealParams or RealParams.PuzzleID == nil then
    _SP.Logger.LogWarn("s_CSM_LP_LanternPlaySystem:OnGameSystemActiveStart, Params has no key PuzzleID")
    return
  end
  if nil == self.CurrentInstanceList[RealParams.PuzzleID] then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_LanternPlaySystem:OnGameSystemActiveStart, PuzzleID:%d is not loaded", RealParams.PuzzleID))
    return
  end
  self.CurrentInstanceList[RealParams.PuzzleID]:SetGameSystemStart(true)
end

function s_CSM_LP_LanternPlaySystem:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  OutDeActivePrepareParams.PlayFadeIn = true
end

function s_CSM_LP_LanternPlaySystem:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log("s_CSM_LP_LanternPlaySystem:OnGameSystemDeActiveStart")
  if self.CurrentResult == nil then
    _SP.Logger.LogWarn("s_CSM_LP_LanternPlaySystem:OnGameSystemDeActiveStart, CurrentResult is nil, default to false")
    self.CurrentResult = false
  end
  self:FinishLanternPlayAfterGameSystemDeActive(self.CurrentResult)
end

function s_CSM_LP_LanternPlaySystem:OnFastTick(DeltaTime)
  if self.CurrentActiveInstance ~= nil and self.CurrentActiveInstance:GetInstancePlaying() == true then
    self.CurrentActiveInstance:OnFastTick(DeltaTime)
  end
end

function s_CSM_LP_LanternPlaySystem:RequestStartLanternPlay(PuzzleID)
  if self.CurrentInstanceList[PuzzleID] ~= nil then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_LanternPlaySystem:RequestStartLanternPlay, PuzzleID:%d already has active instance", PuzzleID))
    return
  end
  local LanternPlayInstance = _SP.LuaClass_CustomConstruct(require(self.SubModuleConfig.LanternPlayInstanceLuaPath), "OnConstruct_Base").New(PuzzleID, self)
  if nil == LanternPlayInstance or nil == LanternPlayInstance.PuzzleInstance then
    _SP.Logger.LogError(string.format("s_CSM_LP_LanternPlaySystem:RequestStartLanternPlay, failed to create instance or puzzle not found, PuzzleID:%d", PuzzleID))
    return
  end
  self.CurrentInstanceList[PuzzleID] = LanternPlayInstance
  local Param = {}
  Param[1] = {}
  Param[1].PuzzleID = PuzzleID
  self:OnGameSystemActiveStart(Param)
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
  end
end

function s_CSM_LP_LanternPlaySystem:OnInstanceReady(PuzzleID)
  if self.CurrentInstanceList[PuzzleID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_LanternPlaySystem:OnInstanceReady, PuzzleID:%d not found in instance list", PuzzleID))
    return
  end
  self:StartPlay(PuzzleID)
end

function s_CSM_LP_LanternPlaySystem:StartPlay(ID)
  _SP.Logger.Log(string.format("s_CSM_LP_LanternPlaySystem:StartPlay, ID:%d", ID))
  self.CurrentActiveInstance = self.CurrentInstanceList[ID]
  self.CurrentActiveInstance:StartPlay()
  local LanternAbility = GetLanternAbility()
  if nil == LanternAbility then
    _SP.Logger.LogError("s_CSM_LP_LanternPlaySystem:StartPlay LanternAbility not found, abort lantern play")
    self.CurrentActiveInstance:EndPlay(false)
    return
  end
  local bEntered, Reason = LanternAbility:TryEnterLantern()
  if not bEntered then
    _SP.Logger.LogError(string.format("s_CSM_LP_LanternPlaySystem:StartPlay TryEnterLantern failed, reason:%s", tostring(Reason)))
    self.CurrentActiveInstance:EndPlay(false)
    return
  end
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
end

function s_CSM_LP_LanternPlaySystem:FinishLanternPlay(bIsSuccess)
  self.CurrentResult = bIsSuccess
  self:OnGameSystemDeActiveStart()
end

function s_CSM_LP_LanternPlaySystem:FinishLanternPlayAfterGameSystemDeActive(bIsSuccess)
  if self.CurrentActiveInstance == nil then
    _SP.Logger.LogWarn("s_CSM_LP_LanternPlaySystem:FinishLanternPlayAfterGameSystemDeActive, CurrentActiveInstance is nil")
    return
  end
  local LanternAbility = GetLanternAbility()
  if nil ~= LanternAbility then
    LanternAbility:TryExitLantern(false)
  end
  local PuzzleID = self.CurrentActiveInstance.PuzzleID
  self.LanternPlayResultBroadcast:Broadcast(PuzzleID, bIsSuccess)
  self.CurrentActiveInstance:FinishPlay(bIsSuccess)
  self.CurrentActiveInstance:Destroy()
  self.CurrentInstanceList[PuzzleID] = nil
  self.CurrentActiveInstance = nil
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
  end
  self.FastTickHandle = nil
  self.CurrentResult = nil
end

function s_CSM_LP_LanternPlaySystem:PauseGame()
  if self.bPause == true then
    return false
  end
  _SP.Logger.Log("s_CSM_LP_LanternPlaySystem:PauseGame")
  self.bPause = true
  return true
end

function s_CSM_LP_LanternPlaySystem:ResumeGame()
  if self.bPause == false then
    return false
  end
  _SP.Logger.Log("s_CSM_LP_LanternPlaySystem:ResumeGame")
  self.bPause = false
  return true
end

return s_CSM_LP_LanternPlaySystem
