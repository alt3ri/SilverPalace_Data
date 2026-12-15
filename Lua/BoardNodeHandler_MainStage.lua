local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandlerBase")
local lt_CSM_CBN_MainStageAnim = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lt_CSM_CBN_MainStageAnim")
local M = setmetatable({}, {__index = Base})

function M.New(owner)
  return setmetatable({owner = owner}, {__index = M})
end

function M:StoryOnClick(DelegateID)
  local o = self.owner
  if o.bInUIAnimState then
    return
  end
  o.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(nil, o.ParentSubModule.SubModuleConfig.DetailsType.Story)
end

function M:StoryOnHover_Gamepad()
  local o = self.owner
  local target = o._ClueBoardCommonBoard and o._ClueBoardCommonBoard.PlayTag or nil
  if target then
    o:FocusDragPanelOnWidgetCenter(target, true)
  end
end

function M:ClearMainBtnBind()
  local o = self.owner
  if o.BindID_StoryClickGamepad then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(o.BindID_StoryClickGamepad)
  end
  o.BindID_StoryClickGamepad = nil
  if o.BindID_StoryHoverGamepad then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(o.BindID_StoryHoverGamepad)
  end
  o.BindID_StoryHoverGamepad = nil
end

function M:InitMainStageWidget()
  local o = self.owner
  self:LoadCaseMainStageWidget(o.CaseID)
end

function M:OnLoadCaseMainStageWidget(MainStageWidgetBP, CaseID)
  local o = self.owner
  local CaseCfg = o:GetCaseUIConfigForBoard(CaseID)
  if not CaseCfg or not CaseCfg.CasePath then
    if not CaseCfg then
      _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] \228\184\187\232\136\158\229\143\176\230\151\160 C_CaseUITable \233\133\141\231\189\174 CaseID=%d\239\188\140\228\187\141\229\176\157\232\175\149\229\163\179\229\177\130\231\187\145\229\174\154\228\184\142\230\141\162\229\155\190", CaseID)
    else
      _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] \228\184\187\232\136\158\229\143\176\230\151\160 CasePath\239\188\136\233\157\153\230\128\129\229\163\179/\228\187\133\230\141\162\229\155\190\239\188\137CaseID=%d", CaseID)
    end
    local shellNodeEarly = o.LayoutMgr and o.LayoutMgr:GetWidgetObj("MainStage")
    if shellNodeEarly and shellNodeEarly.TryBindStoryClickOnMainStageShell then
      shellNodeEarly:TryBindStoryClickOnMainStageShell(o, MainStageWidgetBP)
    end
    o:ApplyClueBoardMainStageShellChrome(MainStageWidgetBP, CaseID)
    o.CaseMainStageWidget = nil
    o:BindMainStageRedDot(MainStageWidgetBP, CaseID)
    return
  end
  o:BindMainStageRedDot(MainStageWidgetBP, CaseID)
  local shellNode = o.LayoutMgr and o.LayoutMgr:GetWidgetObj("MainStage")
  if shellNode and shellNode.TryBindStoryClickOnMainStageShell then
    shellNode:TryBindStoryClickOnMainStageShell(o, MainStageWidgetBP)
  end
  local WidgetName = string.format("UMG_CaseMainStage_%d", CaseID)
  local ExistingController = o.ViewModel:GetWidgetLuaObject(WidgetName)
  if ExistingController then
    self:MountMainStageWidget(ExistingController, MainStageWidgetBP)
    o.CaseMainStageWidget = ExistingController
    return
  end
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = CaseCfg.CasePath,
      ZOrder = 0,
      LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_MainStage"
    }
  }
  o.MainStageUILoadHandleTable = o.MainStageUILoadHandleTable or {}
  local UILoadHandle = o.MainStageUILoadHandleTable[CaseID]
  if not UILoadHandle then
    UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, o.ParentSubModule, WidgetName)
    o.MainStageUILoadHandleTable[CaseID] = UILoadHandle
  end
  UILoadHandle:UnBindWidgetCreatedEvent()
  UILoadHandle:BindWidgetCreatedEvent(self, self.OnCaseMainStageWidgetCreatedFromUILoadHandle, WidgetList, CaseID, MainStageWidgetBP)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function M:OnCaseMainStageWidgetCreatedFromUILoadHandle(_, WidgetList, CaseID, MainStageWidgetBP)
  self:OnCaseMainStageWidgetCreated(WidgetList, CaseID, MainStageWidgetBP)
end

function M:OnCaseMainStageWidgetCreated(WidgetList, CaseID, MainStageWidgetBP)
  local o = self.owner
  local WidgetData = WidgetList[1]
  local WidgetName = WidgetData.WidgetName
  local MainStageController = o.ViewModel:GetWidgetLuaObject(WidgetName)
  if not MainStageController then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] OnCaseMainStageWidgetCreated - \230\156\170\230\137\190\229\136\176\230\142\167\229\136\182\229\153\168 %s", WidgetName)
    return
  end
  MainStageController:SetCaseID(CaseID)
  o.CaseMainStageWidget = MainStageController
  self:MountMainStageWidget(MainStageController, MainStageWidgetBP)
end

function M:MountMainStageWidget(MainStageController, MainStageWidgetBP)
  local o = self.owner
  if not MainStageController or not MainStageWidgetBP then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] MountMainStageWidget - MainStageController or shell is nil")
    return
  end
  local caseRoot = MainStageController.WidgetBP
  if not caseRoot then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] MountMainStageWidget - MainStageController.WidgetBP is nil")
    return
  end
  local commonBoard = MainStageWidgetBP.UMG_Common_Board
  local slotMain = commonBoard and commonBoard.Slot_Main
  if not slotMain then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] MountMainStageWidget - \231\188\186\229\176\145 UMG_Common_Board.Slot_Main\239\188\140\232\175\183\230\160\184\229\175\185 Board \230\167\189\228\189\141\232\147\157\229\155\190")
    return
  end
  slotMain:ClearChildren()
  slotMain:AddChild(caseRoot)
  caseRoot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.UIManager:NotifyAddChildToPanel(slotMain, MainStageWidgetBP, o.ControllerID, caseRoot, MainStageController.ControllerID)
  MainStageController.ViewModel:OpenWidget(MainStageController.WidgetName)
  local caseIDForType = MainStageController.GetCaseID and MainStageController:GetCaseID() or o.CaseID
  o:ApplyClueBoardMainStageShellChrome(MainStageWidgetBP, caseIDForType)
  self:_ApplyMainCaseCompletionAnimation(o, caseRoot, caseIDForType)
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] MountMainStageWidget - \229\183\178\230\140\130\229\136\176 Slot_Main %s", MainStageController.WidgetName)
end

function M:_ApplyMainCaseCompletionAnimation(o, caseRoot, caseID)
  local caseBoardMain = o.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  local caseType = caseBoardMain.CaseSys:GetCaseType(caseID)
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  if caseType ~= e.Main then
    return
  end
  local caseObj = o.CaseModule:GetCaseData(caseID)
  local isFinished = caseObj and caseObj:IsFinished()
  self._bMainCaseCompleteAnimPlayed = isFinished or false
  local animInName = isFinished and "CP_Complete_In" or "CP_Inproge_In"
  local animLoopName = isFinished and "CP_Complete_Loop" or "CP_Inproge_Loop"
  if not caseRoot[animInName] then
    return
  end
  local caseUICfg = o:GetCaseUIConfigForBoard(caseID)
  if caseUICfg then
    local audioID = isFinished and caseUICfg.CaseFinishedAudioID or caseUICfg.CaseAudioID
    if audioID and 0 ~= audioID then
      _SP.AudioUtil.PlayAudioAt2DSync(audioID)
    end
  end
  lt_CSM_CBN_MainStageAnim.Play(o, caseRoot, animInName, animLoopName, "ClueBoard")
end

function M:RefreshMainStageCompleteAnimation(caseRoot, caseID)
  local o = self.owner
  if not (caseRoot and caseID) or 0 == caseID then
    return
  end
  if self._bMainCaseCompleteAnimPlayed then
    return
  end
  local caseBoardMain = o.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  local caseType = caseBoardMain and caseBoardMain.CaseSys and caseBoardMain.CaseSys:GetCaseType(caseID)
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  if caseType ~= e.Main then
    return
  end
  local caseObj = o.CaseModule and o.CaseModule:GetCaseData(caseID)
  if not caseObj or not caseObj:IsFinished() then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] RefreshMainStageCompleteAnimation - \228\184\187\231\186\191\230\161\136\228\187\182\229\174\140\230\136\144\239\188\140\229\136\135\230\141\162\229\174\140\230\136\144\230\128\129\229\138\168\231\148\187 CaseID=%d", caseID)
  self:_ApplyMainCaseCompletionAnimation(o, caseRoot, caseID)
end

function M:OnMainStageWidgetShow(WidgetBP, CaseID)
  self:OnLoadCaseMainStageWidget(WidgetBP, CaseID)
end

function M:LoadCaseMainStageWidget(CaseID)
  local o = self.owner
  o.LayoutMgr:LoadCaseMainStageWidget(CaseID, self, self.OnMainStageWidgetShow)
end

return M
