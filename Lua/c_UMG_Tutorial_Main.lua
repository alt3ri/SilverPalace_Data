local c_UMG_Tutorial_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function c_UMG_Tutorial_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SwitcherTutorialState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local UIGraphicHandBookModule = self.ParentSubModule:GetOtherSubModule("UIGraphicHandBook")
  if not UIGraphicHandBookModule then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Main:OnInitialize() UIGraphicHandBookModule is nil")
    return
  end
  self.HandBookSystem = UIGraphicHandBookModule:GetSubModuleSystem("HandBook")
  if not self.HandBookSystem then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Main:OnInitialize() HandBookSystem is nil")
    return
  end
  local GraphicGuideDataTableType = _SP.DataManager.DBConfig.TableType.C_GraphicGuideBookTable
  if not GraphicGuideDataTableType then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Main:OnInitialize() GraphicGuideDataTableType is nil")
    return
  end
  self.C_GraphicGuideBookTable = _SP.DataManager:GetTable(GraphicGuideDataTableType)
  self.MediaController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Tutorial_Media)
  if not self.MediaController then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Main:OnInitialize() MediaController is nil")
    return
  end
  self.TutorialListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Tutorial.BP_OnEntryInitialized, self, self.OnTutorialListEntryInitialized)
  self.TutorialListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Tutorial.BP_OnEntryReleased, self, self.OnTutorialListInitReleased)
  self.MediaPrevPageHandle = self.MediaController:RegisterPrevPageClickedDelegate(self, self.OnMediaPrevPageClicked)
  self.MediaNextPageHandle = self.MediaController:RegisterNextPageClickedDelegate(self, self.OnMediaNextPageClicked)
  self.MediaPageShownHandle = self.MediaController:RegisterPageShownDelegate(self, self.OnMediaPageShown)
  self.SelectTutorialIndex = -1
  self.SelectStepIndex = 0
  self.TutorialType = 1
  self.TutorialList = {}
  self.GuideSteps = {}
  self.ReadGuideListCache = {}
  self.TutorialItemControllers = {}
  self.TutorialItemClass = _SP.MakeClass("Module/CommonSubModule/SubModule_Tutorial/ChildWidget/cw_TutorialItem_Base")
  self.GuideList = self.HandBookSystem:GetGraphicGuideList()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1860000011)
end

function c_UMG_Tutorial_Main:OnUnInitialize()
  if self.TutorialListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TutorialListInitHandle)
    self.TutorialListInitHandle = nil
  end
  if self.TutorialListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TutorialListReleaseHandle)
    self.TutorialListReleaseHandle = nil
  end
  if self.MediaPrevPageHandle then
    self.MediaController:UnRegisterPrevPageClickedDelegate(self.MediaPrevPageHandle)
    self.MediaPrevPageHandle = nil
  end
  if self.MediaNextPageHandle then
    self.MediaController:UnRegisterNextPageClickedDelegate(self.MediaNextPageHandle)
    self.MediaNextPageHandle = nil
  end
  if self.MediaPageShownHandle then
    self.MediaController:UnRegisterPageShownDelegate(self.MediaPageShownHandle)
    self.MediaPageShownHandle = nil
  end
  for TableIndex, ChildController in pairs(self.TutorialItemControllers) do
    ChildController:UnBindEvents()
  end
  self.TutorialItemControllers = {}
end

function c_UMG_Tutorial_Main:InitSystemFuncParams(SwitchParams)
  self.SwtichParams = SwitchParams
end

function c_UMG_Tutorial_Main:OnShow()
  self:SetWidgetLuaBindingLocalizedText("EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1860000018)
  if self.SwtichParams and self.SwtichParams.TutorialType then
    self.TutorialType = self.SwtichParams.TutorialType
    self.SwtichParams.TutorialType = nil
  end
  self:OnShowTutorialType(self.TutorialType)
  local TabName = self.ParentSubModule.TabNameMap[self.TutorialType] or "search"
  self.ParentSubModule:TrackDataReport_Tutorial_Enter(TabName)
  self:SetupTopTab()
end

function c_UMG_Tutorial_Main:OnHidden()
  local ReadGuides = {}
  for k, v in pairs(self.ReadGuideListCache) do
    if v.ReadState then
      ReadGuides[#ReadGuides + 1] = k
    end
  end
  self.HandBookSystem:ReqReadGuides(ReadGuides)
end

function c_UMG_Tutorial_Main:SetupTopTab()
  local tabWidget
  tabWidget = self.WidgetBP and self.WidgetBP.UMG_Tab_PC
  local tabController = self.ViewModel:GetWidgetLuaObjectByUserWidget(tabWidget)
  if not tabController or not tabController.FormatView then
    _SP.Logger.LogWarn("[SetupTopTab] Tab controller missing")
    return
  end
  local TabNum = #self.C_GraphicGuideBookTable
  local PathList = {}
  for i = 1, TabNum do
    local TutorialInfo = self.C_GraphicGuideBookTable[i]
    if TutorialInfo then
      table.insert(PathList, TutorialInfo.IconPath)
    end
  end
  tabController:FormatView({
    IconPathList = PathList,
    SelectIndex = self.TutorialType,
    OnTabSelected = function(Index)
      self:OnTopTabSelected(Index)
    end
  })
end

function c_UMG_Tutorial_Main:OnTopTabSelected(Index)
  self:OnTutorialTypeChanged(Index)
end

function c_UMG_Tutorial_Main:OnTutorialTypeChanged(TutorialType)
  if self.TutorialType == TutorialType then
    return
  end
  local TabName = self.ParentSubModule.TabNameMap[TutorialType] or "search"
  self.ParentSubModule:TrackDataReport_Tutorial_Click("tab", {current_tab = TabName})
  self.ParentSubModule:UpdateCurrentTab(TabName)
  self.TutorialType = TutorialType
  self:OnShowTutorialType(TutorialType)
end

function c_UMG_Tutorial_Main:OnShowTutorialType(TutorialType)
  if self.SwtichParams and self.SwtichParams.SelectTutorialIndex then
    self.SelectTutorialIndex = self.SwtichParams.SelectTutorialIndex
    self.SwtichParams.SelectTutorialIndex = nil
  else
    self.SelectTutorialIndex = 0
  end
  local TutorialInfo = self.C_GraphicGuideBookTable[TutorialType]
  if TutorialInfo then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", TutorialInfo.TypeText)
  end
  local TutorialList = self.GuideList[TutorialType]
  if TutorialList and #TutorialList > 0 then
    self.TutorialList = TutorialList
    self.WidgetBP.List_Tutorial:BP_SetListItems(#TutorialList)
    self.WidgetBP.List_Tutorial:ScrollToTop()
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      self.WidgetBP.List_Tutorial:BP_SetSelectedItem(0)
    end
    self.WidgetBinding.SwitcherTutorialState = 0
    self:ShowTutorialMedia()
  else
    self.TutorialList = {}
    self.GuideSteps = {}
    self.WidgetBinding.SwitcherTutorialState = 1
  end
end

function c_UMG_Tutorial_Main:OnClickedTutorial(Index)
  self.HandBookSystem:OnGuideAction("BookGuide_Step2")
  self:OnShowTutorial(Index)
  local TutorialInfo = self.TutorialList[Index + 1]
  if TutorialInfo then
    self.ParentSubModule:TrackDataReport_Tutorial_Click("entry", {
      tutorial_id = tostring(TutorialInfo.ID)
    })
    self.ParentSubModule:UpdateCurrentTutorial(tostring(TutorialInfo.ID), 0)
  end
end

function c_UMG_Tutorial_Main:OnShowTutorial(Index)
  if self.SelectTutorialIndex == Index then
    return
  end
  local TableIndex = Index + 1
  local TutorialInfo = self.TutorialList[TableIndex]
  if nil == TutorialInfo then
    return
  end
  local LastChild = self.TutorialItemControllers[self.SelectTutorialIndex + 1]
  if LastChild then
    LastChild:SetSelected(false)
  end
  local CurrentChild = self.TutorialItemControllers[Index + 1]
  if CurrentChild then
    CurrentChild:SetSelected(true)
  end
  self.SelectTutorialIndex = Index
  self.WidgetBP.List_Tutorial:BP_ScrollItemIntoView(Index)
  self.WidgetBP.List_Tutorial:BP_SetSelectedItem(Index)
  self:ShowTutorialMedia()
end

function c_UMG_Tutorial_Main:PlayTutorialItemAnim(Widget, AnimName, StartAtTime)
  if nil == Widget or nil == AnimName or nil == Widget[AnimName] then
    return
  end
  self:StopUserWidgetAnimation(Widget, AnimName)
  self:PlayUserWidgetAnimation({
    WidgetBP = Widget,
    AnimationName = AnimName,
    AnimationParams = {
      StartAtTime = StartAtTime or 0
    }
  })
end

function c_UMG_Tutorial_Main:PlayItemSelectAnim(Widget, bSelected, bInstant)
  if nil == Widget then
    return
  end
  if nil == Widget.SelectAnim and nil == Widget.UnSelectAnim then
    if nil ~= Widget.Panel_Select then
      Widget.Panel_Select:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    return
  end
  self:StopUserWidgetAnimation(Widget, "SelectAnim")
  self:StopUserWidgetAnimation(Widget, "UnSelectAnim")
  if bSelected then
    self:PlayTutorialItemAnim(Widget, "SelectAnim", 0)
    return
  end
  local StartAtTime = 0
  if bInstant and nil ~= Widget.UnSelectAnim then
    local EndTime = Widget.UnSelectAnim:GetEndTime()
    if type(EndTime) == "number" then
      StartAtTime = EndTime
    end
  end
  self:PlayTutorialItemAnim(Widget, "UnSelectAnim", StartAtTime)
end

function c_UMG_Tutorial_Main:ShowTutorialMedia()
  local TutorialInfo = self.TutorialList[self.SelectTutorialIndex + 1]
  if not TutorialInfo then
    return
  end
  self.SelectStepIndex = 0
  self.GuideSteps = TutorialInfo.GuideSteps
  self.GuideID = TutorialInfo.ID
  local bHasPrevEntry = self.SelectTutorialIndex > 0
  local bHasNextEntry = self.SelectTutorialIndex + 1 < #self.TutorialList
  self.MediaController:SetPageList(self:BuildMediaPageList(TutorialInfo.GuideCfg), bHasPrevEntry, bHasNextEntry)
  self.MediaController:ShowPage(0)
end

function c_UMG_Tutorial_Main:BuildMediaPageList(GuideCfg)
  local PageList = {}
  for Index, StepCfg in ipairs(GuideCfg or {}) do
    PageList[#PageList + 1] = {
      GuideIcon = StepCfg.GuideIcon,
      GuideVideo = StepCfg.GuideVideo,
      GuideTitle = StepCfg.GuideTitle,
      GuideContent = StepCfg.GuideContent
    }
  end
  return PageList
end

function c_UMG_Tutorial_Main:OnMediaPrevPageClicked(PageIndex, bEntryOverflow)
  if bEntryOverflow then
    if self.SelectTutorialIndex > 0 then
      self:OnClickedTutorial(self.SelectTutorialIndex - 1)
    end
    return
  end
  self:TrackStepPageClick("page_prev", PageIndex)
  self.SelectStepIndex = PageIndex
end

function c_UMG_Tutorial_Main:OnMediaNextPageClicked(PageIndex, bEntryOverflow)
  if bEntryOverflow then
    if self.SelectTutorialIndex + 1 < #self.TutorialList then
      self:OnClickedTutorial(self.SelectTutorialIndex + 1)
    end
    return
  end
  self:TrackStepPageClick("page_next", PageIndex)
  self.SelectStepIndex = PageIndex
end

function c_UMG_Tutorial_Main:TrackStepPageClick(ButtonName, PageIndex)
  if self.SelectTutorialIndex < 0 or not self.TutorialList then
    return
  end
  local CurrentTutorialInfo = self.TutorialList[self.SelectTutorialIndex + 1]
  if not CurrentTutorialInfo then
    return
  end
  self.ParentSubModule:TrackDataReport_Tutorial_Click(ButtonName, {
    tutorial_id = tostring(CurrentTutorialInfo.ID),
    page_current = PageIndex + 1,
    page_total = #self.GuideSteps
  })
end

function c_UMG_Tutorial_Main:MarkStepRead(CurrentGuide, PageIndex)
  if CurrentGuide.State ~= ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_INVALID then
    return
  end
  local ReadInfo = self.ReadGuideListCache[self.GuideID]
  if nil == ReadInfo then
    ReadInfo = {}
    ReadInfo.ReadState = false
    ReadInfo.StepsInfo = {}
    for StepIndex, StepID in ipairs(self.GuideSteps) do
      ReadInfo.StepsInfo[StepID] = false
    end
    self.ReadGuideListCache[self.GuideID] = ReadInfo
  end
  if ReadInfo.ReadState then
    return
  end
  local CurrentStepID = self.GuideSteps[PageIndex + 1]
  ReadInfo.StepsInfo[CurrentStepID] = true
  for _, bRead in pairs(ReadInfo.StepsInfo) do
    if not bRead then
      return
    end
  end
  ReadInfo.ReadState = true
  local TutorialChild = self.TutorialItemControllers[self.SelectTutorialIndex + 1]
  if TutorialChild then
    TutorialChild:SetReceived(true)
  end
end

function c_UMG_Tutorial_Main:GetWidgetByType(Type)
  local tabWidget
  tabWidget = self.WidgetBP and self.WidgetBP.UMG_Tab_PC.List_Tab
  local Widget = tabWidget
  if not Widget then
    return nil
  end
  for Index, v in pairs(self.C_GraphicGuideBookTable) do
    if v.ID == Type then
      return Widget:GetEntryWidgetFromItem(Index - 1)
    end
  end
  return nil
end

function c_UMG_Tutorial_Main:OnTutorialListEntryInitialized(delegateID, Index, Widget)
  local TableIndex = Index + 1
  local TutorialInfo = self.TutorialList[TableIndex]
  if not TutorialInfo then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Main:OnTutorialListEntryInitialized TutorialInfo is nil, TableIndex:" .. TableIndex)
    return
  end
  local GuideID = TutorialInfo.ID
  local GuideCfg = TutorialInfo.GuideCfg
  if not GuideCfg or not GuideCfg[1] then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Main:OnTutorialListEntryInitialized GuideCfg is nil, GuideID:" .. GuideID)
    return
  end
  local ChildController = self.TutorialItemControllers[TableIndex]
  if nil == ChildController then
    ChildController = self.TutorialItemClass.New(self, {
      OnClicked = self.OnClickedTutorial
    })
    self.TutorialItemControllers[TableIndex] = ChildController
  end
  ChildController:SetEntryWidget(Widget)
  ChildController:SetItemData(TutorialInfo, Index)
  local bReceived = true
  if TutorialInfo.State == ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_INVALID then
    local ReadInfo = self.ReadGuideListCache[GuideID]
    bReceived = ReadInfo and ReadInfo.ReadState or false
  end
  ChildController:UpdateItemUI(self.SelectTutorialIndex == Index, bReceived)
end

function c_UMG_Tutorial_Main:OnTutorialListInitReleased(delegateID, Index, Widget)
  local ChildController = self.TutorialItemControllers[Index + 1]
  if ChildController then
    ChildController:UnBindEvents()
    self.TutorialItemControllers[Index + 1] = nil
  end
  if Widget then
    self:PlayItemSelectAnim(Widget, false, true)
  end
end

function c_UMG_Tutorial_Main:OnMediaPageShown(PageIndex)
  local CurrentGuide = self.TutorialList[self.SelectTutorialIndex + 1]
  if not CurrentGuide then
    return
  end
  self.ParentSubModule:UpdateCurrentTutorial(tostring(CurrentGuide.ID), PageIndex)
  self:MarkStepRead(CurrentGuide, PageIndex)
end

function c_UMG_Tutorial_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TrackDataReport_Tutorial_Leave(2)
  self.HandBookSystem:TryExitSystem()
end

function c_UMG_Tutorial_Main:OnExitKeyExecute()
  local ClickedAudioID = self.WidgetBP.Hotkey_OnClicked
  if ClickedAudioID and 0 ~= ClickedAudioID then
    _SP.AudioUtil.PlayAudioAt2DSync(ClickedAudioID)
  end
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
end

return c_UMG_Tutorial_Main
