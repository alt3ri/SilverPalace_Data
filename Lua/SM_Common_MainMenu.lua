local SM_Common_MainMenu = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_MainMenu.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MainMenu/SMC_Common_MainMenu"):New()
SM_Common_MainMenu.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MainMenu/SL_Common_MainMenu"):New()
local MainMenuSystemFunctionGroup = "MainHUD_MainMenu"
local GetAwayFromStuckSystemFunctionGroup = "GetAwayFromStuck"
local GetAwayFromStuckWaitFrames = 2

function SM_Common_MainMenu:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.MainMenu,
    AudioID = 0,
    WidgetName = "UMG_MainMenu"
  })
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "MailUI")
  self.LeftButtonInfos, self.RightButtonInfos, self.TopButtonInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuLeftTable) or {}, _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuRightTable) or {}, _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuTopTable) or {}
  self.QuickWheelModule = self:GetOtherSubModule("QuickWheelModule")
  self.bMarkAsBackToStartUp = false
  self:CollectJumpIDToRedDotID(self.LeftButtonInfos)
  self:CollectJumpIDToRedDotID(self.RightButtonInfos)
  self:CollectJumpIDToRedDotID(self.TopButtonInfos)
end

function SM_Common_MainMenu:CollectJumpIDToRedDotID(infos)
  if not self.JumpIDToRedDotID then
    self.JumpIDToRedDotID = {}
  end
  for _, info in ipairs(infos or {}) do
    if info.JumpID and info.RedDotID then
      self.JumpIDToRedDotID[info.JumpID] = info.RedDotID
    end
  end
end

function SM_Common_MainMenu:GetRedDotIDByJumpID(jumpID)
  return self.JumpIDToRedDotID and self.JumpIDToRedDotID[jumpID]
end

function SM_Common_MainMenu:OnSystemFunctionActive(Params, SystemFunctionType)
  self._get_away_from_stuck_wait_frames = nil
  self._pending_get_away_from_stuck = nil
  if self.GuideParams then
    self.GuideParams = nil
    return
  end
  self.GuideParams = nil ~= Params.ObserverParams and Params.ObserverParams.Guide_Highlight or nil
  if self.GuideParams then
    return
  end
  local JumpID, PageIndex, IsForce
  if Params.SwitcherParams and (Params.SwitcherParams.JumpID or Params.SwitcherParams.PageIndex) then
    JumpID = Params.SwitcherParams.JumpID
    PageIndex = Params.SwitcherParams.PageIndex
    IsForce = true
  elseif Params.ActiveParams.SystemJump and Params.ActiveParams.SystemJump.IntArgs then
    JumpID = Params.ActiveParams.SystemJump.IntArgs[1]
    IsForce = Params.ActiveParams.SystemJump.IntArgs[2]
  end
  self:OpenWidget("UMG_MainMenu")
  local LuaMainMenu = self:GetViewModel():GetWidgetLuaObject("UMG_MainMenu")
  if JumpID or PageIndex then
    if LuaMainMenu then
      LuaMainMenu:JumpToFuncBtn(JumpID, PageIndex, IsForce)
    else
      self.NeedJumpData = {
        JumpID = JumpID,
        PageIndex = PageIndex,
        IsForce = IsForce
      }
    end
  end
  self.bJumpBack = _SP.SystemFunctionController:IsGroupJumpingBack("MainHUD_MainMenu")
  if self.bJumpBack then
    return
  end
  if not self.QuickWheelModule then
    self.QuickWheelModule = self:GetOtherSubModule("QuickWheelModule")
  end
  if not self.QuickWheelModule then
    return
  end
  self.QuickWheelModule:GetMenu_TrackHelper():ReportExposure({
    Left = self.LeftButtonInfos,
    Right = self.RightButtonInfos,
    Top = self.TopButtonInfos
  })
end

function SM_Common_MainMenu:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  local JumpID, PageIndex, IsForce
  if Params.SwitcherParams ~= nil then
    JumpID = Params.SwitcherParams.JumpID
    PageIndex = Params.SwitcherParams.PageIndex
    IsForce = true
  elseif nil ~= Params.ActiveParams.SystemJump and nil ~= Params.ActiveParams.SystemJump.IntArgs then
    JumpID = Params.ActiveParams.SystemJump.IntArgs[1]
    IsForce = nil ~= Params.ActiveParams.SystemJump.IntArgs[2]
  end
  local LuaMainMenu = self:GetViewModel():GetWidgetLuaObject("UMG_MainMenu")
  if JumpID then
    if LuaMainMenu then
      LuaMainMenu:JumpToFuncBtn(JumpID, PageIndex, IsForce)
    else
      self.NeedJumpData = {
        JumpID = JumpID,
        PageIndex = PageIndex,
        IsForce = IsForce
      }
    end
  end
end

function SM_Common_MainMenu:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy ~= nil and self.HandleProxy:IsSwitcherParamsValuable() then
    self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.MainMenu, {
      JumpID = self.ReturnTargetID,
      PageIndex = self.PageIndex
    })
  end
  self:CloseWidget("UMG_MainMenu")
  self._get_away_from_stuck_wait_frames = nil
  local ShouldSwitchToGetAwayFromStuck = self._pending_get_away_from_stuck
  self._pending_get_away_from_stuck = nil
  if not ShouldSwitchToGetAwayFromStuck then
    return
  end
  local SwitchHandle = self.HandleProxy ~= nil and self.HandleProxy.SwitchHandle or nil
  if nil == SwitchHandle then
    _SP.Logger.LogWarn("[MainMenu] skip GetAwayFromStuck: switch handle is nil")
    return
  end
  if SwitchHandle:IsJumpingOut() then
    _SP.Logger.LogWithGFrameNumber("[MainMenu] skip GetAwayFromStuck: main menu is jumping out")
    return
  end
  local SwitcherHandle = _SP.SystemFunctionController:SwitchFloatingGroup(GetAwayFromStuckSystemFunctionGroup, "active_reason", {}, false)
  if nil == SwitcherHandle then
    _SP.Logger.LogWarn("[MainMenu] switch to GetAwayFromStuck failed after main menu closed")
  end
end

function SM_Common_MainMenu:SetReturnTargetID(InJumpID, InPage)
  self.ReturnTargetID = InJumpID
  self.PageIndex = InPage
end

function SM_Common_MainMenu:GetNeedJumpData()
  return self.NeedJumpData
end

function SM_Common_MainMenu:ClearNeedJumpData()
  self.NeedJumpData = nil
end

function SM_Common_MainMenu:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function SM_Common_MainMenu:RequestBackToStartUp()
  _SP.Logger.LogWithGFrameNumber("SM_Common_MainMenu:RequestBackToStartUp")
  _SP.SceneManager:BackToStartUp(_SP.SceneManager.SceneManagerConfig.BreakOutReason.ExitFromMenu)
end

function SM_Common_MainMenu:NeedAutoTickSystem()
  return true
end

function SM_Common_MainMenu:NeedAutoTickSubModule()
  return true
end

function SM_Common_MainMenu:OnUnInitialize()
  self._get_away_from_stuck_wait_frames = nil
  self._pending_get_away_from_stuck = nil
  self.bMarkAsBackToStartUp = false
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_MainMenu:OnSystemFunctionSwitchAfterStep(_, SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  if SystemFunctionGroup_From == MainMenuSystemFunctionGroup and "SwitchStep_FadeInToBlack" == StepName then
    _SP.AudioUtil.PlayAudioAt2DSync(14068)
    self:CloseWidget("UMG_MainMenu")
  end
end

function SM_Common_MainMenu:CloseMainMenu()
  if self.HandleProxy then
    return self.HandleProxy:TryExitSystem()
  end
  return false
end

function SM_Common_MainMenu:RequestGetAwayFromStuck()
  _SP.Logger.LogWithGFrameNumber("[MainMenu] request GetAwayFromStuck, wait frames = %d", GetAwayFromStuckWaitFrames)
  self._pending_get_away_from_stuck = true
  self._get_away_from_stuck_wait_frames = GetAwayFromStuckWaitFrames
end

function SM_Common_MainMenu:OnCoreTick(DeltaTime)
  if self._get_away_from_stuck_wait_frames then
    self._get_away_from_stuck_wait_frames = self._get_away_from_stuck_wait_frames - 1
    if self._get_away_from_stuck_wait_frames <= 0 then
      self._get_away_from_stuck_wait_frames = nil
      local SwitchHandle = nil ~= self.HandleProxy and self.HandleProxy.SwitchHandle or nil
      if nil == SwitchHandle then
        self._pending_get_away_from_stuck = nil
        _SP.Logger.LogWarn("[MainMenu] skip GetAwayFromStuck: switch handle is nil before close")
      elseif SwitchHandle:IsJumpingOut() then
        self._pending_get_away_from_stuck = nil
        _SP.Logger.LogWithGFrameNumber("[MainMenu] skip GetAwayFromStuck: main menu is jumping out before close")
      elseif not self:CloseMainMenu() then
        self._pending_get_away_from_stuck = nil
        _SP.Logger.LogWarn("[MainMenu] close main menu failed, skip GetAwayFromStuck")
      end
    end
  end
  if self.bMarkAsBackToStartUp == true then
    _SP.SceneManager:BackToStartUp(_SP.SceneManager.SceneManagerConfig.BreakOutReason.ExitFromMenu)
    self.bMarkAsBackToStartUp = false
  end
end

function SM_Common_MainMenu:ShowMainMenu()
  self:OpenWidget("UMG_MainMenu")
end

return SM_Common_MainMenu
