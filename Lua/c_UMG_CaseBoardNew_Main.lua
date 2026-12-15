local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local lt_CSM_CBN_CaseEndingUI = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseEndingUI")
local lt_CSM_CBN_MainStageAnim = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lt_CSM_CBN_MainStageAnim")
local BoardUMGType = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
local STAGE_LOOP_ANIM_NAMES = {
  "CP_Inproge_Loop",
  "CP_Complete_Loop"
}
local Trans_CaseTask = {CaseBoard_MainTitle = 1755100033}

local function hideChapterWidgets(self, visHide)
  self:SetWidgetLuaBindingValue("Txt_ChapterNum_Text", "")
  self:SetWidgetLuaBindingValue("Txt_ChapterName_Text", "")
  self:SetWidgetLuaBindingValue("Txt_ChapterNum_Visibility", visHide)
  self:SetWidgetLuaBindingValue("Txt_ChapterName_Visibility", visHide)
end

local c_UMG_CaseBoardNew_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CaseBoardNew_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Slot_TabPC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_CaseIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_CaseIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTxt_CaseTypeTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_ChapterNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_ChapterNum_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_ChapterName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_ChapterName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = self.CaseModule and self.CaseModule.SubSystems.Case or nil
  self.CaseBoardMainSys = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  self.CaseTypeEnum = _SP.DataManager.DataEnumTypeConfig.CaseType
  self.ChapterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_Chapter) or {}
  self.CaseTypeNameMap = {}
  self.CategoryCaseMap = {}
  self.CategoryList = {}
  self.CurrentCategoryID = nil
  self.CurrentCaseList = {}
  self.CurrentCaseID = nil
  self.CurrentCaseIndex = 0
  self.TargetAttachIndex = nil
  self.EntryBindMap = {}
  self.CaseIconWidgetMap = {}
  self.UILoadHandleTable = {}
  self.BoardUmgLoadHandleTable = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._CaseTypeIconLoadSeq = 0
  self.LineList = {}
  local LineWidgetPath = self.ParentSubModule.SubModuleConfig.LineWidgetPath
  self.LinePoolHandle = _SP.UIManager:CreateUIPool(LineWidgetPath, 10, self.ParentSubModule, nil, self, self.OnLinePoolItemCreatedFinish)
  if not self.LinePoolHandle then
    _SP.Logger.LogError("[CBN_CaseBoardNew_Main] OnInitialize CreateUIPool LineWidget failed")
  end
  self.BindReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_CaseList.BP_OnEntryReleased, self, self.OnCaseListEntryReleased)
  self.BindInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_CaseList.BP_OnEntryInitialized, self, self.OnCaseListInitialized)
  self.BindItemAttached = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_CaseList.BP_OnItemAttached, self, self.OnCaseListItemAttached)
  self.RedDotCaseBoardRegisterIDTable = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function c_UMG_CaseBoardNew_Main:OnUnInitialize()
  lt_CSM_CBN_MainStageAnim.Clear(self)
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  if self.LinePoolHandle then
    _SP.UIManager:DestroyUIPool(self.LinePoolHandle)
    self.LinePoolHandle = nil
  end
  if self.WidgetBP and self.WidgetBP.CircleView_CaseList then
    self.WidgetBP.CircleView_CaseList:ClearItems()
  end
  self:ClearCaseListBind()
  self:ClearTabBind()
  if self._categoryTabControllerID then
    _SP.UIManager.UILoader:DestroyCreatedDynamicController(self._categoryTabControllerID)
    self._categoryTabControllerID = nil
  end
  self:ClearUILoadHandleTable()
  self:RemoveOperation()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self._CaseTypeIconLoadSeq = nil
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
end

function c_UMG_CaseBoardNew_Main:OnShow()
  self._ShowDelayRemaining = self._bDeferRefreshForReturnAnim and 0.2 or 1.41
  if self._ShowDelayTickHandle == nil then
    self._ShowDelayTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnShowDelayTick)
  end
end

function c_UMG_CaseBoardNew_Main:_OnShowDelayTick(DeltaTime)
  self._ShowDelayRemaining = self._ShowDelayRemaining - DeltaTime
  if self._ShowDelayRemaining > 0 then
    return
  end
  if self._ShowDelayTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._ShowDelayTickHandle)
    self._ShowDelayTickHandle = nil
  end
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick_LineAnchor)
  self:BuildCategoryList()
  self.CurrentCategoryID = self:GetDefaultCategoryID(self.CategoryList)
  local pendingCaseID = self.ParentSubModule:GetCurrentCaseID()
  if pendingCaseID and 0 ~= pendingCaseID then
    local pendingCategory = self:_FindCategoryForCase(pendingCaseID)
    if pendingCategory then
      self.CurrentCategoryID = pendingCategory
    end
  end
  self._deferredCaseListRefresh = false
  self:ApplyCategorySelection(self.CurrentCategoryID)
  self:RefreshCategoryTab()
  self:AddOperation()
end

function c_UMG_CaseBoardNew_Main:OnHidden()
  if self._ShowDelayTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._ShowDelayTickHandle)
    self._ShowDelayTickHandle = nil
  end
  self._bDeferRefreshForReturnAnim = nil
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  if self.LinePoolHandle then
    for _, Line in pairs(self.LineList) do
      Line.LineWidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.LinePoolHandle:Push(Line.LineWidgetBP)
    end
  end
  if self.WidgetBP and self.WidgetBP.CircleView_CaseList then
    self.WidgetBP.CircleView_CaseList:ClearItems()
  end
  self.LineList = {}
  self:ClearCaseListBind()
  self:ClearTabBind()
  self:RemoveOperation()
end

function c_UMG_CaseBoardNew_Main:_GetCaseListLineCanvas()
  local root = self.WidgetBP
  if not root then
    return nil
  end
  return root.Panel_Content
end

function c_UMG_CaseBoardNew_Main:OnLinePoolItemCreatedFinish(UIPoolHandle)
  self.LinePoolHandle = UIPoolHandle
  if self.WidgetBP and self.CurrentCaseList and #self.CurrentCaseList > 0 then
    self:RefreshCaseList()
  end
end

function c_UMG_CaseBoardNew_Main:OnCoreTick_LineAnchor(DeltaTime)
  local canvas = self:_GetCaseListLineCanvas()
  if not canvas then
    return
  end
  local LINE_H = 10
  for _, Line in pairs(self.LineList) do
    local pw, cw = Line.PrePointWidget, Line.CurPointWidget
    if pw and cw and Line.LineWidgetBP then
      UE.UUWidgetExtensionHelper.SetWidgetInTwoPoint(pw, cw, canvas, Line.LineWidgetBP, LINE_H)
    end
  end
end

function c_UMG_CaseBoardNew_Main:FindCaseBoardWidgetInMain(CaseID)
  if not (CaseID and self.WidgetBP) or not self.CurrentCaseList then
    return nil
  end
  for Index, CaseObj in ipairs(self.CurrentCaseList) do
    if CaseObj.CaseID == CaseID then
      local TargetItem = self.WidgetBP.CircleView_CaseList:GetEntryWidgetFromItem(Index - 1)
      if TargetItem and TargetItem.UMG_Common_Board then
        return TargetItem.UMG_Common_Board
      end
      return TargetItem
    end
  end
  return nil
end

function c_UMG_CaseBoardNew_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitCaseSystem()
end

function c_UMG_CaseBoardNew_Main:BuildCategoryList()
  self.CaseBoardMainSys:RebuildCategoryData()
  self.CategoryList = self.CaseBoardMainSys:GetCategoryList() or {}
  self.CategoryCaseMap = {}
  for _, CategoryID in ipairs(self.CategoryList) do
    self.CategoryCaseMap[CategoryID] = self.CaseBoardMainSys:GetCaseListByCategory(CategoryID)
  end
end

function c_UMG_CaseBoardNew_Main:RefreshCategoryTab()
  local n = #(self.CategoryList or {})
  local showCaseTypeTabs = n > 1
  local visHide = UE.ESlateVisibility.Collapsed
  local visShow = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Slot_TabPC_Visibility", showCaseTypeTabs and visShow or visHide)
  if not showCaseTypeTabs then
    self:ClearTabBind()
    local PcTab = self.WidgetBP.UMG_Common_Tab_Primary_PC
    local MobileTab = self.WidgetBP.UMG_Common_Tab_Primary_Moblie
    if PcTab then
      PcTab:SetVisibility(visHide)
    end
    if MobileTab then
      MobileTab:SetVisibility(visHide)
    end
    return
  end
  self:ClearTabBind()
  self:SetupCategoryTabListByPlatform()
  local TabController = self:_GetCategoryTabController()
  if not TabController then
    _SP.Logger.LogWarn("[CBN_CaseBoardNew_Main] RefreshCategoryTab Tab controller missing")
    return
  end
  local IconPathList = {}
  local SelectIndex = 1
  for i, CategoryID in ipairs(self.CategoryList) do
    IconPathList[i] = self:_GetCategoryTabIconPath(CategoryID)
    if CategoryID == self.CurrentCategoryID then
      SelectIndex = i
    end
    self:_BuildCategoryRedDotTree(CategoryID)
  end
  TabController:FormatView({
    IconPathList = IconPathList,
    SelectIndex = SelectIndex,
    OnTabSelected = function(Index)
      self:OnCategoryTabSelected(Index)
    end,
    RedDotInfoList = self:_BuildCategoryRedDotInfoList()
  })
end

function c_UMG_CaseBoardNew_Main:_FindCategoryTabController()
  local TabWidget
  TabWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Tab_Primary_PC
  if not TabWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(TabWidget)
end

function c_UMG_CaseBoardNew_Main:_GetCategoryTabController()
  local TabController = self:_FindCategoryTabController()
  if TabController then
    return TabController
  end
  local TabWidget
  TabWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Tab_Primary_PC
  if not TabWidget then
    return nil
  end
  return self:_CreateCategoryTabController(TabWidget)
end

function c_UMG_CaseBoardNew_Main:_CreateCategoryTabController(TabWidget)
  local CppViewModel = self.ViewModel and self.ViewModel.CPPViewModel
  if not CppViewModel or not CppViewModel.CreateLuaControllerFromCPP then
    _SP.Logger.LogWarn("[CBN_CaseBoardNew_Main] _CreateCategoryTabController CppViewModel unavailable")
    return nil
  end
  local ControllerName
  ControllerName = "UMG_Common_Tab_Primary_PC"
  local WidgetPath = UE.UKismetSystemLibrary.GetPathName(TabWidget:GetClass())
  local ControllerID = CppViewModel:CreateLuaControllerFromCPP(ControllerName, TabWidget, self.ControllerID, ControllerName, WidgetPath, -1)
  if type(ControllerID) ~= "number" or ControllerID <= 0 then
    _SP.Logger.LogWarn(string.format("[CBN_CaseBoardNew_Main] _CreateCategoryTabController failed name=%s path=%s", ControllerName, WidgetPath))
    return nil
  end
  self._categoryTabControllerID = ControllerID
  if TabWidget.SetUserWidgetID then
    TabWidget:SetUserWidgetID(ControllerID)
  end
  if TabWidget.UpdateControllerIdToWidgetTree then
    TabWidget:UpdateControllerIdToWidgetTree()
  end
  if TabWidget.TryCreateSubControllerForSPUserWidgetBasesInWidgetTree then
    TabWidget:TryCreateSubControllerForSPUserWidgetBasesInWidgetTree()
  end
  local TabController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if TabController and TabController.OnInitialize_ControllerBase then
    TabController:OnInitialize_ControllerBase()
  end
  return TabController
end

function c_UMG_CaseBoardNew_Main:_GetCategoryTabIconPath(CategoryID)
  local uiRow = lt_CSM_CBN_CaseWidgetTable.FindWidgetUITableRowByCaseType(CategoryID)
  if not uiRow then
    return ""
  end
  local mappingRows = lt_CSM_CBN_CaseWidgetTable.GetMappingRowsForBoardUmgType(BoardUMGType.Top)
  local BoardByte = _SP.DataManager.DataEnumTypeConfig.BoardByteType
  for _, mrow in ipairs(mappingRows) do
    local bt = type(mrow.BoardByteType) == "string" and tonumber(mrow.BoardByteType) or mrow.BoardByteType
    if bt == BoardByte.ImagePath then
      local fieldName = mrow.CaseWidgetTableName
      local path = fieldName and uiRow[fieldName]
      if type(path) == "string" and "" ~= path then
        return path
      end
    end
  end
  return ""
end

function c_UMG_CaseBoardNew_Main:_BuildCategoryRedDotTree(CategoryID)
  if not self.RedDotUIModule then
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local childTypes = {
    RedDotType.Case_NewCase,
    RedDotType.Case_Region_UnclaimedReward,
    RedDotType.Case_Region_StageCluesReady
  }
  for _, Case in pairs(self.CategoryCaseMap[CategoryID] or {}) do
    for _, childType in ipairs(childTypes) do
      self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = RedDotType.Case_CaseBoardSide,
          DynamicId = CategoryID
        },
        {
          RedDotConfigType = childType,
          DynamicId = Case.CaseID
        }
      })
    end
  end
end

function c_UMG_CaseBoardNew_Main:_BuildCategoryRedDotInfoList()
  local infoList = {}
  for i, CategoryID in ipairs(self.CategoryList) do
    infoList[i] = {
      RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_CaseBoardSide,
      DynamicID = CategoryID
    }
  end
  return infoList
end

function c_UMG_CaseBoardNew_Main:_FindCategoryForCase(CaseID)
  for _, catID in ipairs(self.CategoryList) do
    local caseList = self.CategoryCaseMap[catID]
    if caseList then
      for _, caseObj in ipairs(caseList) do
        if caseObj.CaseID == CaseID then
          return catID
        end
      end
    end
  end
  return nil
end

function c_UMG_CaseBoardNew_Main:GetDefaultCategoryID(CategoryList)
  return self.CaseBoardMainSys:GetDefaultCategoryID(CategoryList)
end

function c_UMG_CaseBoardNew_Main:GetDefaultCaseIndex(CaseList, CategoryID)
  return self.CaseBoardMainSys:GetDefaultCaseIndex(CaseList, CategoryID)
end

function c_UMG_CaseBoardNew_Main:ApplyCategorySelection(CategoryID)
  self.CaseBoardMainSys:SetCurrentCategoryID(CategoryID)
  self.CurrentCategoryID = CategoryID
  self.CurrentCaseList = self.CategoryCaseMap[CategoryID] or {}
  self.TargetAttachIndex = self:GetDefaultCaseIndex(self.CurrentCaseList, CategoryID)
  local pendingCaseID = self.ParentSubModule:GetCurrentCaseID()
  if pendingCaseID and 0 ~= pendingCaseID then
    for i, caseObj in ipairs(self.CurrentCaseList) do
      if caseObj.CaseID == pendingCaseID then
        self.TargetAttachIndex = i - 1
        break
      end
    end
  end
  self.CurrentCaseIndex = 0
  self.CurrentCaseID = nil
  self:RefreshCaseList()
  self:RefreshTopBarForCurrentCase()
end

function c_UMG_CaseBoardNew_Main:OnCategoryTabSelected(Index)
  local CategoryID = self.CategoryList and self.CategoryList[Index]
  if not CategoryID or CategoryID == self.CurrentCategoryID then
    return
  end
  self:ApplyCategorySelection(CategoryID)
end

function c_UMG_CaseBoardNew_Main:RefreshCaseList()
  if self._deferredCaseListRefresh then
    return
  end
  if not self.LinePoolHandle then
    _SP.Logger.LogWarn("[CBN_CaseBoardNew_Main] RefreshCaseList\239\188\154LinePoolHandle \230\156\170\229\176\177\231\187\170\239\188\140\229\190\133 OnLinePoolItemCreatedFinish \229\144\142\233\135\141\229\136\183")
    return
  end
  if not self.LinePoolHandle.bCreateFinished then
    _SP.Logger.LogWarn("[CBN_CaseBoardNew_Main] RefreshCaseList\239\188\154LinePool \229\176\154\230\156\170 CreateFinished\239\188\140\229\190\133 OnLinePoolItemCreatedFinish \229\144\142\233\135\141\229\136\183")
    return
  end
  self:ClearCaseListBind()
  self:_UpdateStageLoopFocus(nil)
  local Count = #self.CurrentCaseList
  self.WidgetBP.CircleView_CaseList:BP_SetListItems(Count)
  _SP.UIManager:SwitchFocus(self.WidgetBP.CircleView_CaseList)
  if Count > 0 then
    local attachIdx = self.TargetAttachIndex or Count - 1
    self.WidgetBP.CircleView_CaseList:BP_ScrollItemIntoView(attachIdx)
    self.WidgetBP.CircleView_CaseList:JumpToItemByIndex(attachIdx)
  end
  self:UpdateRedDotIndicator()
end

function c_UMG_CaseBoardNew_Main:OnCaseListFirstInit()
  for _, Line in pairs(self.LineList) do
    if Line.LineWidgetBP and Line.LineWidgetBP.Common_In then
      Line.LineWidgetBP:PlayAnimation(Line.LineWidgetBP.Common_In)
    end
  end
end

function c_UMG_CaseBoardNew_Main:OnCaseListInitialized(DelegateID, Index, Widget)
  _SP.Logger.LogFormat("[CBN_CaseBoardNew_Main] OnCaseListInitialized - Index: %s", tostring(Index))
  local CaseObj = self.CurrentCaseList[Index + 1]
  if not CaseObj then
    return
  end
  local CaseCfg = CaseObj.CaseUICfg
  if not CaseCfg then
    return
  end
  if Widget.UMG_Common_Board then
    self.CaseBoardMainSys:ApplySwitcherContentFromCaseID(Widget.UMG_Common_Board, CaseObj.CaseID, self.IconLoader, self)
    Widget.UMG_Common_Board.PlayTag:SetVisibility(UE.ESlateVisibility.Collapsed)
    local commonBoard = Widget.UMG_Common_Board
    self.CaseBoardMainSys:ApplyCommonBoardCaseNameTitle(commonBoard, self.ViewModel, CaseObj.CaseID)
    self.CaseBoardMainSys:ApplyCaseBoardRegionProgressText(commonBoard, CaseObj.CaseID)
    if commonBoard.Img_DecoText then
      commonBoard.Img_DecoText:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if commonBoard.Panel_Title then
      commonBoard.Panel_Title:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if commonBoard.Switcher_TitleState then
      commonBoard.Switcher_TitleState:SetActiveWidgetIndex(1)
    end
    self:_ApplyCaseWidgetStyleForBoard(commonBoard, CaseObj.CaseID)
    if commonBoard.Switcher_Complete then
      local caseType = self.CaseSys:GetCaseType(CaseObj.CaseID)
      local bMultiEnding = self.CaseSys:IsCaseMultiEnding(CaseObj.CaseID)
      if caseType == self.CaseTypeEnum.Main then
        commonBoard.Switcher_Complete:SetVisibility(UE.ESlateVisibility.Collapsed)
      elseif lt_CSM_CBN_CaseEndingUI.IsCompleteTagVisible(CaseObj, CaseObj.CaseID, bMultiEnding) then
        if bMultiEnding then
          local text = _SP.MultiLanguageManager:GetLanguageTransData(1755100066)
          commonBoard.UMG_CompleteDeduction.SPTxt_Tag:SetText(text)
          local idx = self.CaseBoardMainSys:GetSwitcherContentIndexForCaseType(self.CaseTypeEnum.Deduction)
          commonBoard.Switcher_Complete:SetActiveWidgetIndex(idx)
        else
          local idx = self.CaseBoardMainSys:GetSwitcherContentIndexForCaseType(self.CaseTypeEnum.Side)
          commonBoard.Switcher_Complete:SetActiveWidgetIndex(idx)
        end
        commonBoard.Switcher_Complete:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        commonBoard.Switcher_Complete:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  if self.LinePoolHandle and self.LinePoolHandle.bCreateFinished then
    local currentCaseList = self.CurrentCaseList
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
      local preBoard = PreWidget.UMG_Common_Board
      local curBoard = Widget.UMG_Common_Board
      if preBoard and curBoard then
        local PinR = preBoard.Img_PinRight
        local PinL = curBoard.Img_PinLeft
        if PinR and PinL then
          local LineWidgetBP = self.LinePoolHandle:Pick(self.ParentSubModule, self)
          if LineWidgetBP then
            local LineTable
            LineTable = {
              PrePointWidget = PinR,
              CurPointWidget = PinL,
              LineWidgetBP = LineWidgetBP
            }
            LineTable.LineWidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            self.LineList[Index] = LineTable
          end
        end
      end
    end
    if NextWidget and not self.LineList[Index + 1] then
      local nextBoard = NextWidget.UMG_Common_Board
      local curBoard = Widget.UMG_Common_Board
      if nextBoard and curBoard then
        local PinLNext = nextBoard.Img_PinLeft
        local PinRCur = curBoard.Img_PinRight
        if PinLNext and PinRCur then
          local LineWidgetBP = self.LinePoolHandle:Pick(self.ParentSubModule, self)
          if LineWidgetBP then
            local LineTable
            LineTable = {
              PrePointWidget = PinLNext,
              CurPointWidget = PinRCur,
              LineWidgetBP = LineWidgetBP
            }
            LineTable.LineWidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            self.LineList[Index + 1] = LineTable
          end
        end
      end
    end
  end
  local ClickArea = Widget.UMG_Common_Board.Btn_ClickArea
  if ClickArea then
    local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickArea.OnClicked, self, self.OnCaseItemClicked, Index, CaseObj.CaseID)
    self.EntryBindMap[Index] = BindID
  end
  local CaseID = CaseObj.CaseID
  local EntryWidget = Widget
  if self.RedDotUIModule then
    self.RedDotCaseBoardRegisterIDTable = self.RedDotCaseBoardRegisterIDTable or {}
    if self.RedDotCaseBoardRegisterIDTable[CaseID] then
      for _, RegisterID in pairs(self.RedDotCaseBoardRegisterIDTable[CaseID]) do
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
      end
    end
    self.RedDotCaseBoardRegisterIDTable[CaseID] = {}
    self.RedDotCaseBoardRegisterIDTable[CaseID][_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_NewCase] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_NewCase, EntryWidget.UMG_Common_Board.UMG_Common_RedDot, CaseID)
    self.RedDotCaseBoardRegisterIDTable[CaseID][_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_Region_UnclaimedReward] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_Region_UnclaimedReward, EntryWidget.UMG_Common_Board.UMG_Common_RedDot, CaseID)
    self.RedDotCaseBoardRegisterIDTable[CaseID][_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_Region_StageCluesReady] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_Region_StageCluesReady, EntryWidget.UMG_Common_Board.UMG_Common_RedDot, CaseID)
  end
  if Widget.UMG_Common_Board and Widget.UMG_Common_Board.Common_In then
    Widget.UMG_Common_Board:PlayAnimation(Widget.UMG_Common_Board.Common_In)
  end
  if CaseCfg.CasePath then
    self:LoadCaseIconWidget(CaseObj.CaseID, CaseCfg.CasePath, Widget)
  end
end

function c_UMG_CaseBoardNew_Main:OnCaseListEntryReleased(DelegateID, Index)
  local LineIndex = self.LineList[Index + 1] and Index + 1 or Index
  if self.LineList[LineIndex] and self.LinePoolHandle then
    self.LineList[LineIndex].LineWidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.LinePoolHandle:Push(self.LineList[LineIndex].LineWidgetBP)
    self.LineList[LineIndex] = nil
  end
  _SP.Logger.LogFormat("[CBN_CaseBoardNew_Main] OnCaseListEntryReleased - Index: %s", tostring(Index))
  local CaseObj = self.CurrentCaseList and self.CurrentCaseList[Index + 1]
  if CaseObj then
    self:_StopCaseStageLoop(CaseObj.CaseID)
    if self.RedDotUIModule then
      local CaseID = CaseObj.CaseID
      if self.RedDotCaseBoardRegisterIDTable[CaseID] then
        for _, RegisterID in pairs(self.RedDotCaseBoardRegisterIDTable[CaseID]) do
          self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
        end
        self.RedDotCaseBoardRegisterIDTable[CaseID] = {}
      end
    end
  end
  local BindID = self.EntryBindMap[Index]
  if BindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    self.EntryBindMap[Index] = nil
  end
end

function c_UMG_CaseBoardNew_Main:OnCaseListItemAttached(DelegateID, Index, Widget)
  if self.TargetAttachIndex and self.TargetAttachIndex ~= Index then
    return
  end
  self.TargetAttachIndex = nil
  local CaseObj = self.CurrentCaseList[Index + 1]
  if not CaseObj then
    return
  end
  local prevIndex = self.CurrentCaseIndex
  self.CurrentCaseIndex = Index
  self.CurrentCaseID = CaseObj.CaseID
  self.CaseBoardMainSys:SetCurrentCaseIndex(Index)
  self:_UpdateStageLoopFocus(self.CurrentCaseID)
  local newBoard = self.WidgetBP.CircleView_CaseList:GetEntryWidgetFromItem(Index)
  if newBoard and newBoard.UMG_Common_Board and newBoard.UMG_Common_Board.Switcher_TitleState then
    newBoard.UMG_Common_Board.Switcher_TitleState:SetActiveWidgetIndex(0)
  end
  if nil ~= prevIndex and prevIndex ~= Index then
    local prevBoard = self.WidgetBP.CircleView_CaseList:GetEntryWidgetFromItem(prevIndex)
    if prevBoard and prevBoard.UMG_Common_Board and prevBoard.UMG_Common_Board.Switcher_TitleState then
      prevBoard.UMG_Common_Board.Switcher_TitleState:SetActiveWidgetIndex(1)
    end
  end
end

function c_UMG_CaseBoardNew_Main:RefreshTopBarForCurrentCase()
  local caseIndex = (self.TargetAttachIndex or 0) + 1
  local CaseObj = self.CurrentCaseList[caseIndex]
  if not CaseObj then
    return
  end
  self:RefreshChapterText(CaseObj.CaseUICfg, CaseObj.CaseID)
  self:RefreshCaseBoardTopBarForCase(CaseObj.CaseID)
end

function c_UMG_CaseBoardNew_Main:RefreshCaseBoardTopBarForCase(caseID)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", Trans_CaseTask.CaseBoard_MainTitle)
  if not caseID then
    return
  end
  local systemTitle = self.CaseBoardMainSys:GetCaseTypeSubtitleText(caseID)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", systemTitle)
  self:SetWidgetLuaBindingValue("SPTxt_CaseTypeTitle_Text", systemTitle)
  self:_RefreshCaseBoardCaseTypeIcon(caseID)
  self:_RefreshCaseBoardTitleColors(caseID)
end

function c_UMG_CaseBoardNew_Main:_RefreshCaseBoardTitleColors(caseID)
  if not caseID or not self.CaseSys then
    return
  end
  local caseType = self.CaseSys:GetCaseType(caseID)
  local e = self.CaseTypeEnum
  local idx = 1
  if caseType == e.Side then
    idx = 2
  elseif caseType == e.Deduction then
    idx = 3
  elseif caseType == e.Region then
    idx = 4
  end
  local titleColorArr = self.WidgetBP and self.WidgetBP.CaseTypeTitle
  if not titleColorArr then
    return
  end
  local color = titleColorArr[idx]
  if not color then
    return
  end
  local slate = UE.FSlateColor()
  slate.SpecifiedColor = color
  if self.WidgetBP.SPTxt_CaseTypeTitle then
    self.WidgetBP.SPTxt_CaseTypeTitle:SetColorAndOpacity(slate)
  end
  if self.WidgetBP.Img_CaseIcon then
    self.WidgetBP.Img_CaseIcon:SetColorAndOpacity(color)
  end
end

function c_UMG_CaseBoardNew_Main:_RefreshCaseBoardCaseTypeIcon(caseID)
  if not self.CaseSys or not self.IconLoader then
    return
  end
  self._CaseTypeIconLoadSeq = (self._CaseTypeIconLoadSeq or 0) + 1
  local seq = self._CaseTypeIconLoadSeq
  local caseType = self.CaseSys:GetCaseType(caseID)
  local row = lt_CSM_CBN_CaseWidgetTable.FindWidgetUITableRowByCaseType(caseType)
  local path = row and row.CaseTypeImagePath
  if type(path) ~= "string" or "" == path then
    self:SetWidgetLuaBindingValue("Img_CaseIcon_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self.IconLoader:LoadIcon(path, self, self._OnCaseBoardCaseTypeIconLoaded, seq)
end

function c_UMG_CaseBoardNew_Main:_OnCaseBoardCaseTypeIconLoaded(texture, loadSeq)
  if loadSeq ~= self._CaseTypeIconLoadSeq then
    return
  end
  if not texture then
    self:SetWidgetLuaBindingValue("Img_CaseIcon_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("Img_CaseIcon_SetBrushFromTexture", texture)
  self:SetWidgetLuaBindingValue("Img_CaseIcon_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CaseBoardNew_Main:RefreshChapterText(CaseUICfg, caseID)
  local visShow = UE.ESlateVisibility.SelfHitTestInvisible
  local visHide = UE.ESlateVisibility.Collapsed
  if not caseID or not self.CaseSys then
    hideChapterWidgets(self, visHide)
    return
  end
  if self.CaseSys:GetCaseType(caseID) ~= self.CaseTypeEnum.Main then
    hideChapterWidgets(self, visHide)
    return
  end
  self:SetWidgetLuaBindingValue("Txt_ChapterNum_Visibility", visShow)
  self:SetWidgetLuaBindingValue("Txt_ChapterName_Visibility", visShow)
  if not CaseUICfg then
    self:SetWidgetLuaBindingValue("Txt_ChapterNum_Text", "")
    self:SetWidgetLuaBindingValue("Txt_ChapterName_Text", "")
    return
  end
  if 0 == CaseUICfg.ChapterID then
    self:SetWidgetLuaBindingValue("Txt_ChapterNum_Text", "")
    self:SetWidgetLuaBindingValue("Txt_ChapterName_Text", "")
    return
  end
  local ChapterCfg = self.ChapterTable[CaseUICfg.ChapterID]
  if not ChapterCfg then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Txt_ChapterNum_Text", ChapterCfg.NumID)
  self:SetWidgetLuaBindingLocalizedText("Txt_ChapterName_Text", ChapterCfg.NameID)
end

function c_UMG_CaseBoardNew_Main:OnCaseItemClicked(DelegateID, Index, CaseID)
  if self.CurrentCaseIndex == Index then
    self:EnterClueBoard(CaseID)
    if self.RedDotUIModule then
      self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_NewCase, {CaseID})
    end
    return
  end
  self.TargetAttachIndex = Index
  self.WidgetBP.CircleView_CaseList:SetAttachedItemByIndex(Index)
end

function c_UMG_CaseBoardNew_Main:EnterClueBoard(CaseID)
  if not CaseID then
    return
  end
  self.CurrentCaseID = CaseID
  self._bSkipCommonOut = true
  self._bReturnFromClueBoard = true
  self.ParentSubModule:SetCurrentCaseID(CaseID)
  self.ParentSubModule:OpenWidget("UMG_ClueBoardNew_Entrance")
end

function c_UMG_CaseBoardNew_Main:PlayCommonStateAnimation(TargetState)
  if "Common_Out" == TargetState and self._bSkipCommonOut then
    self._bSkipCommonOut = false
    self:Common_Out_OnAnimationEnd()
    return
  end
  if "Common_In" == TargetState and self._bReturnFromClueBoard then
    self._bReturnFromClueBoard = false
    self._bDeferRefreshForReturnAnim = true
    self:StopCurrentStateAnimation()
    self:PlayAnimation("Anim_Return_In", 0, 1, 0, 1, false, "Common_In_OnAnimationEnd", true)
    self.CurrentInAnimationPlayState = "Common_In"
    return
  end
  c_UMG_CaseBoardNew_Main.Super.PlayCommonStateAnimation(self, TargetState)
end

function c_UMG_CaseBoardNew_Main:LoadCaseIconWidget(CaseID, CasePath, EntryWidget)
  local WidgetName = string.format("UMG_CaseIcon_%d", CaseID)
  local ExistingController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if ExistingController then
    self:MountIconWidget(ExistingController, EntryWidget)
    return
  end
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = CasePath,
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_UMG_MainStage"
    }
  }
  local UILoadHandle = self.UILoadHandleTable[CaseID]
  if not UILoadHandle then
    UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
    self.UILoadHandleTable[CaseID] = UILoadHandle
  end
  UILoadHandle:UnBindWidgetCreatedEvent()
  UILoadHandle:BindWidgetCreatedEvent(self, self.OnCaseIconWidgetCreated, WidgetList, CaseID, EntryWidget)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function c_UMG_CaseBoardNew_Main:OnCaseIconWidgetCreated(_, WidgetList, CaseID, EntryWidget)
  local WidgetName = WidgetList[1].WidgetName
  local IconController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not IconController then
    return
  end
  if IconController.SetCaseID then
    IconController:SetCaseID(CaseID)
  end
  self.CaseIconWidgetMap[CaseID] = IconController
  self:MountIconWidget(IconController, EntryWidget)
end

function c_UMG_CaseBoardNew_Main:_ApplyCaseWidgetStyleForBoard(commonBoard, caseID)
  if not (commonBoard and self.CaseSys) or not self.IconLoader then
    return
  end
  local styleRow = lt_CSM_CBN_CaseWidgetTable.GetStyleRowWithMainCaseOverrides(caseID, self.CaseSys)
  if not styleRow then
    return
  end
  lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
    styleRow = styleRow,
    boardUmgType = _SP.DataManager.DataEnumTypeConfig.BoardUMGType.Board,
    widgetBP = commonBoard,
    iconLoader = self.IconLoader,
    owner = self,
    onUmgPath = self.OnBoardUmgPathLoaded
  })
end

local lt_UMGPathWidgetLuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_Common_UMGPathWidget"

function c_UMG_CaseBoardNew_Main:OnBoardUmgPathLoaded(_mapping, slot, umgPath, styleRow)
  local WidgetName = string.format("Brd_%s", tostring(_mapping and _mapping.BoardUMGType or ""))
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = umgPath,
      ZOrder = 0,
      LuaFile = lt_UMGPathWidgetLuaFile
    }
  }
  local umgType = _mapping and _mapping.BoardUMGType
  if nil == umgType then
    return
  end
  local oldHandle = self.BoardUmgLoadHandleTable[umgType]
  if oldHandle then
    oldHandle:ReleaseAll()
  end
  local UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
  self.BoardUmgLoadHandleTable[umgType] = UILoadHandle
  UILoadHandle:UnBindWidgetCreatedEvent()
  UILoadHandle:BindWidgetCreatedEvent(self, self.OnBoardUmgPathWidgetCreated, WidgetList, slot, styleRow)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function c_UMG_CaseBoardNew_Main:OnBoardUmgPathWidgetCreated(_, WidgetList, slot, styleRow)
  local WidgetName = WidgetList[1].WidgetName
  local Controller = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not Controller or not slot then
    return
  end
  slot:ClearChildren()
  slot:AddChild(Controller.WidgetBP)
  Controller.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if styleRow and Controller.WidgetBP and Controller.WidgetBP.UMG_BoardAssets_TitleDecFrame and self.CaseSys and self.IconLoader then
    local iconPath = styleRow.CaseBoardTitleIconPath
    if type(iconPath) == "string" and "" ~= iconPath then
      self.IconLoader:LoadIcon(iconPath, self, self._OnTitleIconImgLoaded, Controller.WidgetBP.UMG_BoardAssets_TitleDecFrame, "Img_TitleDec_Icon")
    end
  end
  if Controller.WidgetBP and Controller.WidgetBP.UMG_BoardAssets_TitleDecFrame then
    local frame = Controller.WidgetBP.UMG_BoardAssets_TitleDecFrame
    if frame.Common_In then
      frame:PlayAnimation(frame.Common_In)
    end
  end
end

function c_UMG_CaseBoardNew_Main:_OnTitleIconImgLoaded(texture, widgetBP, imageName)
  if not texture or not widgetBP then
    _SP.Logger.LogWarn("[CBN_CaseBoardNew_Main] texture or widgetBP is not valid \239\188\140imageName=%s", imageName)
    return
  end
  local img = widgetBP[imageName]
  if not img then
    _SP.Logger.LogWarn("[CBN_CaseBoardNew_Main] img widgetBP is not valid \239\188\140imageName=%s", imageName)
    return
  end
  local imageMaterial = img:GetDynamicMaterial()
  if imageMaterial then
    imageMaterial:SetTextureParameterValue("BaseColorTexture", texture)
  end
end

function c_UMG_CaseBoardNew_Main:MountIconWidget(IconController, EntryWidget)
  local Slot = EntryWidget.UMG_Common_Board.Slot_Main
  Slot:ClearChildren()
  Slot:AddChild(IconController.WidgetBP)
  IconController.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:_ApplyIconMainCaseCompletionAnimation(IconController)
end

function c_UMG_CaseBoardNew_Main:_ApplyIconMainCaseCompletionAnimation(IconController)
  local caseID = IconController.GetCaseID and IconController:GetCaseID()
  if not caseID then
    return
  end
  local animInName, animLoopName = self:_ResolveCaseStageAnimNames(caseID)
  if not animInName then
    return
  end
  local caseRoot = IconController.WidgetBP
  if not caseRoot[animInName] then
    return
  end
  self:_ClearStageLoops(caseRoot)
  lt_CSM_CBN_MainStageAnim.Play(self, caseRoot, animInName, animLoopName, "CaseBoard", function()
    return self:_IsCaseStageCenter(caseID)
  end)
end

function c_UMG_CaseBoardNew_Main:_ClearStageLoops(caseRoot)
  if not caseRoot then
    return
  end
  for _, animLoopName in ipairs(STAGE_LOOP_ANIM_NAMES) do
    lt_CSM_CBN_MainStageAnim.StopLoop(self, caseRoot, animLoopName)
  end
end

function c_UMG_CaseBoardNew_Main:_IsCaseStageCenter(caseID)
  return self:_GetCenterCaseID() == caseID
end

function c_UMG_CaseBoardNew_Main:_GetCenterCaseID()
  local caseList = self.CurrentCaseList
  if not caseList or 0 == #caseList then
    return nil
  end
  if self.CurrentCaseID then
    for _, caseObj in ipairs(caseList) do
      if caseObj.CaseID == self.CurrentCaseID then
        return self.CurrentCaseID
      end
    end
  end
  local centerIndex = self.TargetAttachIndex
  if nil == centerIndex then
    centerIndex = #caseList - 1
  end
  local caseObj = caseList[centerIndex + 1]
  return caseObj and caseObj.CaseID or nil
end

function c_UMG_CaseBoardNew_Main:_ResolveCaseStageAnimNames(caseID)
  if not caseID then
    return nil, nil
  end
  if self.CaseSys:GetCaseType(caseID) ~= self.CaseTypeEnum.Main then
    return nil, nil
  end
  local caseObj = self.CaseModule:GetCaseData(caseID)
  local bFinished = caseObj and caseObj:IsFinished()
  if bFinished then
    return "CP_Complete_In", "CP_Complete_Loop"
  end
  return "CP_Inproge_In", "CP_Inproge_Loop"
end

function c_UMG_CaseBoardNew_Main:_UpdateStageLoopFocus(newCaseID)
  if self.CaseIconWidgetMap then
    for caseID in pairs(self.CaseIconWidgetMap) do
      if caseID ~= newCaseID then
        self:_StopCaseStageLoop(caseID)
      end
    end
  end
  if newCaseID then
    self:_ResumeCaseStageLoop(newCaseID)
  end
end

function c_UMG_CaseBoardNew_Main:_StopCaseStageLoop(caseID)
  local IconController = self.CaseIconWidgetMap and self.CaseIconWidgetMap[caseID]
  local caseRoot = IconController and IconController.WidgetBP
  if not caseRoot then
    return
  end
  if IconController.GetCaseID and IconController:GetCaseID() ~= caseID then
    return
  end
  local _, animLoopName = self:_ResolveCaseStageAnimNames(caseID)
  if not animLoopName then
    return
  end
  lt_CSM_CBN_MainStageAnim.StopLoop(self, caseRoot, animLoopName)
end

function c_UMG_CaseBoardNew_Main:_ResumeCaseStageLoop(caseID)
  local IconController = self.CaseIconWidgetMap and self.CaseIconWidgetMap[caseID]
  local caseRoot = IconController and IconController.WidgetBP
  if not caseRoot then
    return
  end
  if IconController.GetCaseID and IconController:GetCaseID() ~= caseID then
    return
  end
  local animInName, animLoopName = self:_ResolveCaseStageAnimNames(caseID)
  local animLoop = animLoopName and caseRoot[animLoopName]
  if not animLoop then
    return
  end
  local animIn = animInName and caseRoot[animInName]
  if animIn and caseRoot.IsAnimationPlaying and caseRoot:IsAnimationPlaying(animIn) then
    return
  end
  if caseRoot.IsAnimationPlaying and caseRoot:IsAnimationPlaying(animLoop) then
    return
  end
  caseRoot:PlayAnimation(animLoop, 0, 0)
end

function c_UMG_CaseBoardNew_Main:ClearCaseListBind()
  for Index, BindID in pairs(self.EntryBindMap) do
    if BindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    end
    self.EntryBindMap[Index] = nil
  end
  if self.RedDotUIModule then
    for _, RegisterIDTbl in pairs(self.RedDotCaseBoardRegisterIDTable or {}) do
      for _, RegisterID in pairs(RegisterIDTbl or {}) do
        if RegisterID then
          self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
        end
      end
    end
  end
  self.RedDotCaseBoardRegisterIDTable = {}
end

function c_UMG_CaseBoardNew_Main:ClearTabBind()
  local TabController = self:_FindCategoryTabController()
  if TabController and TabController.ClearView then
    TabController:ClearView()
  end
end

function c_UMG_CaseBoardNew_Main:SetupCategoryTabListByPlatform()
  local PcTab = self.WidgetBP.UMG_Common_Tab_Primary_PC
  local MobileTab = self.WidgetBP.UMG_Common_Tab_Primary_Moblie
  if PcTab then
    PcTab:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if MobileTab then
    MobileTab:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CaseBoardNew_Main:ClearUILoadHandleTable()
  for _, Handle in pairs(self.UILoadHandleTable) do
    Handle:ReleaseAll()
  end
  self.UILoadHandleTable = {}
  for _, Handle in pairs(self.BoardUmgLoadHandleTable) do
    Handle:ReleaseAll()
  end
  self.BoardUmgLoadHandleTable = {}
  self.CaseIconWidgetMap = {}
end

function c_UMG_CaseBoardNew_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_CaseBoardNew_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  if self.WidgetBP.Overlay_Operation then
    local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
    OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  end
  self:InitGamepadTip()
end

function c_UMG_CaseBoardNew_Main:InitGamepadTip()
  if not self.OperationController then
    return
  end
  local OperationListGamepad = {
    {DescID = 1755100051},
    {DescID = 1000002001},
    {DescID = 1000002003}
  }
  self.OperationController:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_CaseBoardNew_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_CaseBoardNew_Main:UpdateRedDotIndicator()
  local RedDotIndicatorController = self.ViewModel:GetWidgetLuaObject("UMG_RedDotIndicator_Horizontal")
  if RedDotIndicatorController then
    local CurrentCaseListCount = #self.CurrentCaseList
    if 0 == CurrentCaseListCount then
      RedDotIndicatorController:CleanRedDot()
    else
      for i = 1, #self.CurrentCaseList do
        local CaseID = self.CurrentCaseList[i].CaseID
        local EntryWidgetIndex = i - 1
        RedDotIndicatorController:AddEntryRedDotInfo(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_NewCase, EntryWidgetIndex, CaseID)
        RedDotIndicatorController:AddEntryRedDotInfo(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_Region_UnclaimedReward, EntryWidgetIndex, CaseID)
        RedDotIndicatorController:AddEntryRedDotInfo(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_Region_StageCluesReady, EntryWidgetIndex, CaseID)
      end
      RedDotIndicatorController:UpdateRedDot()
    end
  end
end

return c_UMG_CaseBoardNew_Main
