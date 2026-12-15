local UMG_CaseMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local EnumCaseType = _SP.DataManager.DataEnumTypeConfig.CaseType

function UMG_CaseMain:OnInitialize()
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnInitialize - \230\161\136\228\187\182\228\184\187\231\149\140\233\157\162\229\136\157\229\167\139\229\140\150\229\188\128\229\167\139")
  self.GeneratedVMBindInfo_ReadOnly = {
    ChapterNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTypeName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CaseType = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_0 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SubVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CaseModule = _SP.ModuleManager.CurrentModule.SubModules.CaseModule
  self.CaseUIModule = _SP.ModuleManager.CurrentModule.SubModules.CaseUIModule
  self.CaseUISys = self.ParentSubModule.SubSystems.CaseUI
  self.CaseSys = self.CaseModule.SubSystems.Case
  self.ChapterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_Chapter)
  self.CaseUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseUITable)
  self.CaseType = EnumCaseType.Main
  self.CaseListButtonBindIDList = {}
  self.CurrentCaseIndex = 0
  self.CaseIconWidgetMap = {}
  self.LineList = {}
  local LineWidget = self.ParentSubModule.SubModuleConfig.LineWidgetPath
  self.LinePoolHandle = _SP.UIManager:CreateUIPool(LineWidget, 10, self.ParentSubModule, nil, self, self.OnLinePoolItemCreatedFinish)
  if not self.LinePoolHandle then
    _SP.Logger.LogError("[C_Case_UI][CaseMain] OnInitialize CreateUIPool LineWidget failed")
  end
  self.BindReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_CaseList.BP_OnEntryReleased, self, self.OnCaseListEntryReleased)
  self.BindInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_CaseList.BP_OnEntryInitialized, self, self.OnCaseListInitialized)
  self.BindFirstInit = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CircleView_CaseList.BP_OnListInitFinished, self, self.OnCaseListFirstInit)
  self.BindItemAttached = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_CaseList.BP_OnItemAttached, self, self.OnCaseListItemAttached)
  self.CommonUI = self:GetOtherSubModule("CommonUI")
  if self.CommonUI then
    self.TabIconListCreateFinishBindID = self.CommonUI:RegisterOnTabIconListCreateFinished(self, self.OnTabIconListCreateFinished)
    self.CommonUI:CreateTabIconListWidget("UMG_CaseMain", self.WidgetBP.CanvasPanel_Up)
  else
    _SP.Logger.LogWarn("[C_Case_UI][CaseMain] OnInitialize - CommonUI is nil")
  end
  self.Popup = self:GetOtherSubModule("Popup")
  self.UILoadHandleTable = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnInitialize - \230\161\136\228\187\182\228\184\187\231\149\140\233\157\162\229\136\157\229\167\139\229\140\150\229\174\140\230\136\144")
end

function UMG_CaseMain:OnUnInitialize()
  if self.LinePoolHandle then
    _SP.UIManager:DestroyUIPool(self.LinePoolHandle)
    self.LinePoolHandle = nil
  end
  if self.BindReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindReleased)
    self.BindReleased = nil
  end
  if self.BindInitialized then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitialized)
    self.BindInitialized = nil
  end
  if self.BindItemAttached then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindItemAttached)
    self.BindItemAttached = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.CaseIconWidgetMap then
    for CaseID, IconController in pairs(self.CaseIconWidgetMap) do
      if IconController and IconController.WidgetName then
        self.ViewModel:CloseWidget(IconController.WidgetName)
      end
    end
  end
  self.CaseIconWidgetMap = {}
  if self.TabIconListCreateFinishBindID then
    self.CommonUI:UnRegisterOnTabIconListCreateFinished(self.TabIconListCreateFinishBindID)
    self.TabIconListCreateFinishBindID = nil
  end
  if self.CommonUI then
    self.CommonUI:DestroyCreatedUserWidget("UMG_CaseMain")
  end
  if self.WidgetLoadHandles then
    for _, value in pairs(self.WidgetLoadHandles) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(value)
    end
    self.WidgetLoadHandles = {}
  end
  if self.WidgetCreateHandles then
    for _, value in pairs(self.WidgetCreateHandles) do
      _SP.UIManager.UILoader:DestroyCreatedUserWidget(value)
    end
    self.WidgetCreateHandles = {}
  end
  self:ClearUILoadHandleTable()
end

function UMG_CaseMain:ClearCaseListBind()
  for Index, BindIDMap in pairs(self.CaseListButtonBindIDList) do
    if BindIDMap then
      for EventType, BindID in pairs(BindIDMap) do
        if BindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
        end
      end
    end
  end
  self.CaseListButtonBindIDList = {}
end

function UMG_CaseMain:ClearUILoadHandleTable()
  for _, value in pairs(self.UILoadHandleTable) do
    value:ReleaseAll()
  end
  self.UILoadHandleTable = {}
end

function UMG_CaseMain:GetWidgetByCaseID(CaseID)
  local currentCaseList = self.CaseUISys:GetCurrentCaseList()
  if not currentCaseList then
    return nil
  end
  for Index, caseObj in pairs(currentCaseList) do
    if caseObj.CaseID == CaseID then
      local Widget = self.WidgetBP.CircleView_CaseList:GetEntryWidgetFromItem(Index - 1)
      if Widget then
        return Widget
      else
        return nil
      end
    end
  end
end

function UMG_CaseMain:RefreshCaseList()
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] RefreshCaseList - \229\188\128\229\167\139\229\136\183\230\150\176\230\161\136\228\187\182\229\136\151\232\161\168,\230\161\136\228\187\182\231\177\187\229\158\139: %d", self.CaseType)
  if not self.LinePoolHandle or not self.LinePoolHandle.bCreateFinished then
    _SP.Logger.LogWarn("[C_Case_UI][CaseMain] RefreshCaseList - LinePoolHandle\230\156\170\229\136\157\229\167\139\229\140\150,\230\151\160\230\179\149\229\136\183\230\150\176\229\136\151\232\161\168")
    return
  end
  local currentCaseList = self.CaseUISys:GetCurrentCaseList()
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] RefreshCaseList - \232\142\183\229\143\150\229\136\176\230\161\136\228\187\182\229\136\151\232\161\168\230\149\176\233\135\143: %d", #currentCaseList)
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  local bHasCurrentCase = false
  if CurrentCaseID then
    for _, caseObj in ipairs(currentCaseList) do
      if caseObj.CaseID == CurrentCaseID then
        bHasCurrentCase = true
        break
      end
    end
  end
  if not bHasCurrentCase then
    if #currentCaseList > 0 then
      self.TurnToCaseIndex = #currentCaseList - 1
    else
      self.TurnToCaseIndex = 0
    end
  else
    for index, caseObj in ipairs(currentCaseList) do
      if caseObj.CaseID == CurrentCaseID then
        self.TurnToCaseIndex = index - 1
        break
      end
    end
  end
  self.WidgetBP.CircleView_CaseList:BP_SetListItems(#currentCaseList)
  self.WidgetBP.CircleView_CaseList:SetAttachedItemByIndex(self.TurnToCaseIndex)
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] RefreshCaseList - \229\136\183\230\150\176\229\136\151\232\161\168\229\174\140\230\136\144,\232\174\190\231\189\174\228\184\173\229\191\131\231\180\162\229\188\149: %d", self.TurnToCaseIndex)
end

function UMG_CaseMain:OnLinePoolItemCreatedFinish(UIPoolHandle)
  self.LinePoolHandle = UIPoolHandle
  self:OnCaseTypeChanged(self.CaseType)
end

function UMG_CaseMain:OnShow()
  self:SetStaticText()
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  local ChapterNum = self.CaseUISys:GetChapterNum()
  local ChapterData = self.ChapterTable[ChapterNum]
  if ChapterData then
    self:SetWidgetLuaBindingLocalizedText("ChapterNum", ChapterData.NumID)
    self:SetWidgetLuaBindingLocalizedText("ChapterName", ChapterData.NameID)
  end
  self.WidgetBP.UMG_ClueBoard_Thinking_Btn:PlayAnimation(self.WidgetBP.UMG_ClueBoard_Thinking_Btn.Common_In)
  self:RefreshCaseList()
  self:ShowStaticText()
  self.isFirstInit = true
  self.firstInitCaseList = {}
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:AddOperation()
end

function UMG_CaseMain:OnTabIconListCreateFinished(Tag)
  local subCaseList = self.CaseUISys:GetCaseListByChapter(0)
  if 0 == #subCaseList then
    return
  end
  if "UMG_CaseMain" == Tag then
    self.CommonUI:ShowTabIconListWidget("UMG_CaseMain", 2, {
      "/Game/UI/Common/Atlas/Icon/Task_System/Task_Tab/icon_task_zhuxian.icon_task_zhuxian",
      "/Game/UI/Common/Atlas/Icon/Task_System/Task_Tab/icon_task_zhixian.icon_task_zhixian"
    }, self, self.OnTabClicked, 1)
  end
end

function UMG_CaseMain:OnTabClicked(caseType)
  self:OnCaseTypeChanged(caseType)
end

function UMG_CaseMain:OnCaseTypeChanged(caseType)
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnCaseTypeChanged - \230\161\136\228\187\182\231\177\187\229\158\139\229\136\135\230\141\162: %d -> %d", self.CaseType, caseType)
  self.CaseType = caseType
  if caseType == EnumCaseType.Main then
    self.CaseUISys:SetChapterNum(1)
    self:SetWidgetLuaBindingValue("SubVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("CaseType", 0)
    self:SetWidgetLuaBindingLocalizedText("ChapterTypeName", 1101000003)
  else
    local subCaseList = self.CaseUISys:GetCaseListByChapter(0)
    if 0 == #subCaseList then
      self.Popup:ShowToastWidgetByID(1010900066)
      return
    end
    self.CaseUISys:SetChapterNum(0)
    self:SetWidgetLuaBindingValue("SubVisibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CaseType", 1)
    self:SetWidgetLuaBindingLocalizedText("ChapterTypeName", 1101000004)
  end
  self.CurrentCaseID = nil
  self.CaseUISys:SetCurrentCaseID(0)
  self:RefreshCaseList()
end

function UMG_CaseMain:Common_In_OnAnimationEnd()
  self.Super.Super.Common_In_OnAnimationEnd(self)
end

function UMG_CaseMain:OnHidden()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:ClearCaseListBind()
  self:RemoveOperation()
end

function UMG_CaseMain:OnCaseListFirstInit(DelegateID)
  for Index, Line in pairs(self.LineList) do
    Line.LineWidgetBP:PlayAnimation(Line.LineWidgetBP.Common_In)
  end
  self.isFirstInit = false
  _SP.UIManager:ResetCurrentNavigationView(true)
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP.CircleView_CaseList, self.TurnToCaseIndex)
end

function UMG_CaseMain:OnCaseListInitialized(DelegateID, Index, Widget)
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnCaseListInitialized - \229\136\157\229\167\139\229\140\150\230\161\136\228\187\182\229\136\151\232\161\168\233\161\185,Index: %d", Index)
  local currentCaseList = self.CaseUISys:GetCurrentCaseList()
  local CaseObj = currentCaseList[Index + 1]
  local CaseID = CaseObj.CaseID
  local CaseCfg = CaseObj.CaseUICfg
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnCaseListInitialized - \230\161\136\228\187\182\228\191\161\230\129\175: CaseID=%d, CaseName=%s", CaseID, _SP.MultiLanguageManager:GetLanguageTransData(CaseCfg.NameID))
  local CaseIconPath = CaseCfg.IconPath
  if CaseIconPath then
    self.IconLoader:LoadIcon(CaseIconPath, self, self.OnLoadImage, Widget, "Img_CaseIcon", "CaseUI")
  end
  Widget.TextBlock_CaseName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CaseCfg.NameID))
  if not self.CaseListButtonBindIDList[Index] then
    self.CaseListButtonBindIDList[Index] = {}
  end
  local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, self.OnCaseListButtonClicked, Index, CaseID)
  self.CaseListButtonBindIDList[Index].OnClicked = BindID
  local HoverBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnHovered, self, self.OnCaseListButtonHovered, Widget)
  self.CaseListButtonBindIDList[Index].OnHovered = HoverBindID
  local UnhoverBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnUnhovered, self, self.OnCaseListButtonUnhovered, Widget)
  self.CaseListButtonBindIDList[Index].OnUnhovered = UnhoverBindID
  local PreWidget
  if 0 == Index then
    PreWidget = nil
  else
    PreWidget = self.WidgetBP.CircleView_CaseList:GetEntryWidgetFromItem(Index - 1)
  end
  local NextWidget
  if Index == #currentCaseList then
    NextWidget = nil
  else
    NextWidget = self.WidgetBP.CircleView_CaseList:GetEntryWidgetFromItem(Index + 1)
  end
  if PreWidget and not self.LineList[Index] then
    local LineWidgetBP = self.LinePoolHandle:Pick(self.ParentSubModule, self)
    if LineWidgetBP then
      local LineTable = {}
      LineTable.PrePointWidget = PreWidget.Img_ClueBoard_Pic_Top_Right
      LineTable.CurPointWidget = Widget.Img_ClueBoard_Pic_Top_Left
      LineTable.LineWidgetBP = LineWidgetBP
      LineTable.LineWidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.LineList[Index] = LineTable
    end
  end
  if NextWidget and not self.LineList[Index + 1] then
    local LineWidgetBP = self.LinePoolHandle:Pick(self.ParentSubModule, self)
    if LineWidgetBP then
      local LineTable = {}
      LineTable.PrePointWidget = NextWidget.Img_ClueBoard_Pic_Top_Left
      LineTable.CurPointWidget = Widget.Img_ClueBoard_Pic_Top_Right
      LineTable.LineWidgetBP = LineWidgetBP
      LineTable.LineWidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.LineList[Index + 1] = LineTable
    end
  end
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnCaseListInitialized - Index: %s", tostring(Index))
  if self.CaseType == EnumCaseType.Main then
    Widget.Switch_State:SetActiveWidgetIndex(0)
    Widget.Switch_Panel:SetActiveWidgetIndex(1)
    Widget.Switch_BranchLine_BG:SetActiveWidgetIndex(0)
    Widget.Switch_CaseBG:SetActiveWidgetIndex(0)
  else
    Widget.Switch_State:SetActiveWidgetIndex(1)
    Widget.Switch_Panel:SetActiveWidgetIndex(0)
    Widget.Switch_BranchLine_BG:SetActiveWidgetIndex(1)
    Widget.Switch_CaseBG:SetActiveWidgetIndex(1)
  end
  if CaseCfg and CaseCfg.CasePath then
    self:LoadCaseIconWidget(CaseID, CaseCfg.CasePath, Widget)
  end
  if Index ~= self.CurrentCaseIndex then
    Widget:PlayAnimationReverse(Widget.Choose)
  else
    Widget:PlayAnimation(Widget.Choose)
  end
  if self.isFirstInit then
    self.firstInitCaseList[CaseID] = true
  end
end

function UMG_CaseMain:OnCaseListEntryReleased(DelegateID, Index)
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnCaseListEntryReleased - Index: %s", tostring(Index))
  local BindIDMap = self.CaseListButtonBindIDList[Index]
  if BindIDMap then
    for EventType, BindID in pairs(BindIDMap) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
        _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnCaseListEntryReleased - \233\135\138\230\148\190\231\187\145\229\174\154ID: Index=%d, EventType=%s", Index, EventType)
      end
    end
    self.CaseListButtonBindIDList[Index] = nil
  end
  local LineIndex = self.LineList[Index + 1] and Index + 1 or Index
  if self.LineList[LineIndex] then
    self.LineList[LineIndex].LineWidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.LinePoolHandle:Push(self.LineList[LineIndex].LineWidgetBP)
    _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnCaseListEntryReleased - Push Line: %s", tostring(LineIndex))
    self.LineList[LineIndex] = nil
  end
end

function UMG_CaseMain:OnCaseListButtonHovered(DelegateID, Widget)
end

function UMG_CaseMain:OnCaseListButtonUnhovered(DelegateID, Widget)
end

function UMG_CaseMain:OnCaseListButtonClicked(DelegateID, Index, CaseID)
  self.ParentSubModule:OnGuideAction("Clue_Step3")
  if self.CurrentCaseIndex == Index then
    self.ParentSubModule:SetCurrentCaseID(CaseID)
    local CaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseID)
    local CaseType = _SP.DataManager.DataEnumTypeConfig.CaseType.Main
    if CaseCfg then
      CaseType = CaseCfg.CaseType
    end
    _SP.SystemFunctionController:SwitchMutexGroup("ClueBoard", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ClueBoard", {CaseID = CaseID, CaseType = CaseType}, false)
    return
  end
  self.TurnToCaseIndex = Index
  self.WidgetBP.CircleView_CaseList:SetAttachedItemByIndex(Index)
end

function UMG_CaseMain:OnCaseListItemAttached(DelegateID, Index, Widget)
  if self.TurnToCaseIndex and self.TurnToCaseIndex ~= Index then
    return
  end
  if not Widget then
    _SP.Logger.LogWarn("[C_Case_UI][CaseMain] OnCaseListItemAttached - Widget\228\184\186\231\169\186,Index: %d", Index)
    return
  end
  self.TurnToCaseIndex = nil
  if self.CurrentCaseIndex == Index then
    return
  end
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] OnCaseListItemAttached - \230\161\136\228\187\182\229\136\151\232\161\168\228\184\173\229\191\131\233\161\185\229\143\152\229\140\150,Index: %d -> %d", self.CurrentCaseIndex, Index)
  local OldCaseIndex = self.CurrentCaseIndex
  self.CurrentCaseIndex = Index
  local currentCaseList = self.CaseUISys:GetCurrentCaseList()
  local CaseObj = currentCaseList[Index + 1]
  if not CaseObj then
    return
  end
  if self.CurrentCaseID then
    local WidgetName = string.format("UMG_CaseIcon_%d", self.CurrentCaseID)
    local IconController = self.ViewModel:GetWidgetLuaObject(WidgetName)
    if IconController then
      IconController.WidgetBP:StopAnimation(IconController.WidgetBP.Common_Loop)
    end
  end
  self.CurrentCaseID = CaseObj.CaseID
  Widget:PlayAnimation(Widget.Choose)
  if OldCaseIndex ~= Index and OldCaseIndex >= 0 then
    local PreviousWidget = self.WidgetBP.CircleView_CaseList:GetEntryWidgetFromItem(OldCaseIndex)
    if PreviousWidget then
      PreviousWidget:PlayAnimationReverse(PreviousWidget.Choose)
    end
  end
  local WidgetName = string.format("UMG_CaseIcon_%d", self.CurrentCaseID)
  local IconController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if IconController then
    IconController.WidgetBP:PlayAnimation(IconController.WidgetBP.Common_Loop, 0, 0)
  end
end

function UMG_CaseMain:OnLoadImage(Image, Widget, ImageName)
  Widget[ImageName]:SetBrushFromTexture(Image, true)
end

function UMG_CaseMain:GetCaseType(CaseID)
  return self.CaseSys:GetCaseType(CaseID)
end

function UMG_CaseMain:Button_MindPalace_OnButtonClicked()
  self.CaseModule:TravelToCaseMindPalace(self.CurrentCaseID)
end

function UMG_CaseMain:Close_Btn_OnClicked()
  self.ParentSubModule:TryExitCaseSystem()
end

function UMG_CaseMain:OnCoreTick(DeltaTime)
  for Index, Line in pairs(self.LineList) do
    local PrePointWidget = Line.PrePointWidget
    local CurPointWidget = Line.CurPointWidget
    UE.UUWidgetExtensionHelper.SetWidgetInTwoPoint(PrePointWidget, CurPointWidget, self.WidgetBP.CanvasPanel_Main, Line.LineWidgetBP, 10)
  end
end

function UMG_CaseMain:SetStaticText()
  self:SetWidgetLuaBindingLocalizedText("StaticText_0", 1101000002)
end

function UMG_CaseMain:LoadCaseIconWidget(CaseID, CasePath, EntryWidget)
  local WidgetName = string.format("UMG_CaseIcon_%d", CaseID)
  _SP.Logger.LogFormat("[C_Case_UI][CaseMain] LoadCaseIconWidget - \229\188\128\229\167\139\229\138\160\232\189\189\230\161\136\228\187\182\229\155\190\230\160\135,CaseID: %d, WidgetName: %s", CaseID, WidgetName)
  local ExistingController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if ExistingController then
    _SP.Logger.LogFormat("[C_Case_UI][CaseMain] LoadCaseIconWidget - \229\155\190\230\160\135Widget\229\183\178\229\173\152\229\156\168,\231\155\180\230\142\165\230\140\130\232\189\189: %s", WidgetName)
    self:MountIconWidget(ExistingController, EntryWidget, WidgetName)
    return
  end
  if not EntryWidget.Panel_Icon then
    _SP.Logger.LogError("[C_Case_UI][CaseMain] LoadCaseIconWidget - Panel_Icon\228\184\141\229\173\152\229\156\168,CaseID: %d", CaseID)
    return
  end
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = CasePath,
      ZOrder = 0,
      LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_MainStage"
    }
  }
  local UILoadHandle = self.UILoadHandleTable[CaseID]
  if nil == UILoadHandle then
    UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
    self.UILoadHandleTable[CaseID] = UILoadHandle
  end
  UILoadHandle:UnBindWidgetCreatedEvent()
  UILoadHandle:BindWidgetCreatedEvent(self, self.OnCaseIconWidgetCreated, WidgetList, CaseID, EntryWidget)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function UMG_CaseMain:OnCaseIconWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, CaseID, EntryWidget)
  self.WidgetCreateHandles = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, self.OnCaseIconWidgetCreated, WidgetList, CaseID, EntryWidget)
  self.WidgetLoadHandles = {}
end

function UMG_CaseMain:OnCaseIconWidgetCreated(_, WidgetList, CaseID, EntryWidget)
  self.WidgetCreateHandles = {}
  local WidgetData = WidgetList[1]
  local WidgetName = WidgetData.WidgetName
  local IconController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not IconController then
    _SP.Logger.LogError("[C_Case_UI][CaseMain] OnCaseIconWidgetCreated - \230\156\170\230\137\190\229\136\176\230\142\167\229\136\182\229\153\168 %s", WidgetName)
    return
  end
  IconController:SetCaseID(CaseID)
  self.CaseIconWidgetMap[CaseID] = IconController
  self:MountIconWidget(IconController, EntryWidget, WidgetName)
end

function UMG_CaseMain:MountIconWidget(IconController, EntryWidget, WidgetName)
  if not EntryWidget.Panel_Icon then
    _SP.Logger.LogError("[C_Case_UI][CaseMain] MountIconWidget - EntryWidget.Panel_Icon is nil")
    return
  end
  EntryWidget.Panel_Icon:ClearChildren()
  EntryWidget.Panel_Icon:AddChild(IconController.WidgetBP)
  IconController.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.firstInitCaseList[IconController.CaseID] then
    IconController.WidgetBP:PlayAnimation(IconController.WidgetBP.Common_In)
    self.firstInitCaseList[IconController.CaseID] = nil
  end
  _SP.Logger.LogFormat("UMG_CaseMain:MountIconWidget - \230\140\130\232\189\189Icon Widget\229\136\176Panel_Icon\228\184\139 %s", WidgetName)
end

function UMG_CaseMain:OnExitKeyExecute()
  self:Close_Btn_OnClicked()
end

function UMG_CaseMain:ShowStaticText()
  self:SetWidgetLuaBindingLocalizedText("StaticText_3", 1101200003)
end

function UMG_CaseMain:AddOperation()
end

function UMG_CaseMain:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1010700145},
    {DescID = 1080100013},
    {DescID = 1080100011}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function UMG_CaseMain:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function UMG_CaseMain:OnInputDeviceChanged(deviceType)
  if 2 == deviceType then
    _SP.UIManager:ResetCurrentNavigationView(true)
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.CircleView_CaseList, self.CurrentCaseIndex)
  end
end

function UMG_CaseMain:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
      self.CommonUI:SwitchSelectIndex("UMG_CaseMain", math.max(self.CaseType - 1, 0))
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
      self.CommonUI:SwitchSelectIndex("UMG_CaseMain", math.min(self.CaseType + 1, 2))
      return true
    end
  end
  return false
end

return UMG_CaseMain
