local M = {}

function M.Install(Cls)
  local function ColumnRoot(column)
    return string.format("DetectiveNotebook%02d", column)
  end
  
  local function ResolveGamePadBtnVisibility(bShow, isGamepad)
    return bShow and isGamepad and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  end
  
  local STAGE_Y_OFFSETS = {
    [3] = {
      [1] = 1783,
      [2] = 4,
      [3] = -1771
    },
    [2] = {
      [1] = 900,
      [2] = -876
    },
    [1] = {
      [1] = 180
    }
  }
  
  local function ResolveBossAvatarBlock(Root, flatPrefix)
    if not Root or not flatPrefix then
      return nil
    end
    local colIdx = flatPrefix:find("_BossAvatar")
    if not colIdx then
      return nil
    end
    local ColBlock = Root[flatPrefix:sub(1, colIdx - 1)]
    return ColBlock and ColBlock.BossAvatar or nil
  end
  
  local function TrySetBossBlockName(Root, prefix, text)
    if not Root then
      return false
    end
    local BossBlock = ResolveBossAvatarBlock(Root, prefix)
    if not BossBlock then
      return false
    end
    local TxtKilled = BossBlock.Text_KilledName
    local TxtName = BossBlock.Text_Name
    local ok = false
    if TxtKilled and TxtKilled.SetText then
      TxtKilled:SetText(text)
      ok = true
    end
    if TxtName and TxtName.SetText then
      TxtName:SetText(text)
      ok = true
    end
    return ok
  end
  
  local function SetBossNameForPrefix(host, Prefix, text)
    local root = host.WidgetBP
    if not TrySetBossBlockName(root, Prefix, text) then
      host:SetBindingProperty(Prefix .. "_Text_KilledName_Text", text)
      host:SetBindingProperty(Prefix .. "_Text_Name_Text", text)
    end
  end
  
  local function ResolveWidgetFromFlatPrefix(Root, flatPrefix)
    if not (Root and flatPrefix) or "" == flatPrefix then
      return nil
    end
    local uiCol, suffix = flatPrefix:match("^DetectiveNotebook(%d+)_(.+)$")
    if not uiCol or not suffix then
      return nil
    end
    local colKey = string.format("DetectiveNotebook%02d", tonumber(uiCol))
    local colBlock = Root[colKey]
    return colBlock and colBlock[suffix] or nil
  end
  
  local function ResolveHostPrefixWidget(host, flatPrefix)
    return ResolveWidgetFromFlatPrefix(host.WidgetBP, flatPrefix)
  end
  
  local function GetWidgetAnim(Widget, animName)
    if not Widget or not animName then
      return nil
    end
    return Widget[animName]
  end
  
  local function StopWidgetAnim(Widget, anim)
    if Widget and anim and Widget.StopAnimation then
      Widget:StopAnimation(anim)
    end
  end
  
  local function PlayWidgetAnimForward(Widget, anim)
    if not Widget or not anim then
      return
    end
    StopWidgetAnim(Widget, anim)
    if Widget.PlayAnimation then
      Widget:PlayAnimation(anim)
    end
  end
  
  local function PlayNamedAnimForward(Widget, animName)
    PlayWidgetAnimForward(Widget, GetWidgetAnim(Widget, animName))
  end
  
  local function ResolveStageColumnWidget(host, dataStageIdx)
    local root = host.WidgetBP
    if not root or not host.CurrentHuntObject then
      return nil
    end
    local colCap = host.GetNotebookActualColumnCount and host:GetNotebookActualColumnCount() or 0
    if colCap < 1 then
      return nil
    end
    local stage = math.max(1, math.min(dataStageIdx or 1, colCap))
    return root[string.format("DetectiveNotebook%02d", colCap - stage + 1)]
  end
  
  local function ApplySelectedOnWidget(Widget, bSelected)
    if not Widget then
      return
    end
    local selectedAnim = GetWidgetAnim(Widget, "SelectedAnim")
    if bSelected then
      StopWidgetAnim(Widget, GetWidgetAnim(Widget, "Hover"))
      PlayWidgetAnimForward(Widget, selectedAnim)
    else
      StopWidgetAnim(Widget, selectedAnim)
    end
  end
  
  local function ApplySelectedByPrefix(host, flatPrefix, bSelected)
    ApplySelectedOnWidget(ResolveHostPrefixWidget(host, flatPrefix), bSelected)
  end
  
  local kSwitchCompletedOrClaimed = 0
  local kSwitchNormal = 1
  local kSwitchActivatedOrClaimable = 2
  
  local function MapProgressOrTruthState(N, progressOrTruthSwitch)
    if progressOrTruthSwitch == kSwitchCompletedOrClaimed then
      return N.Get
    end
    if progressOrTruthSwitch == kSwitchActivatedOrClaimable then
      return N.Collected
    end
    return N.Lock
  end
  
  local function MapRewardState(N, rewardSwitch)
    if rewardSwitch == kSwitchCompletedOrClaimed then
      return N.Get
    end
    if rewardSwitch == kSwitchActivatedOrClaimable then
      return N.Collected
    end
    return N.Lock
  end
  
  local function ApplyNodePanels(nodeRoot, state, N)
    if not nodeRoot or not N then
      return
    end
    local showLock = state == N.Lock
    local showCollected = state == N.Collected
    local showGet = state == N.Get
    local PL = nodeRoot.Panel_Lock
    local PC = nodeRoot.Panel_Collected
    local PG = nodeRoot.Panel_Get
    local visCollapsed = UE.ESlateVisibility.Collapsed
    local visSelfHitTest = UE.ESlateVisibility.SelfHitTestInvisible
    if PL and PL.SetVisibility then
      PL:SetVisibility(showLock and visSelfHitTest or visCollapsed)
    end
    if PC and PC.SetVisibility then
      PC:SetVisibility(showCollected and visSelfHitTest or visCollapsed)
    end
    if PG and PG.SetVisibility then
      PG:SetVisibility(showGet and visSelfHitTest or visCollapsed)
    end
  end
  
  local function ApplyRibbonEntryState(entryWidget, state, N, ItemIndex, slotCount, localText)
    if not entryWidget then
      return
    end
    local node = entryWidget.Node
    if node then
      ApplyNodePanels(node, state, N)
      local switchIndex = 1
      if 0 == ItemIndex then
        switchIndex = 0
      elseif 1 == ItemIndex then
        switchIndex = 2
      end
      local wsLock = node.WidgetSwitcher_Lock
      local wsCollected = node.WidgetSwitcher_Collected
      local wsGet = node.WidgetSwitcher_Get
      if wsLock and wsLock.SetActiveWidgetIndex then
        wsLock:SetActiveWidgetIndex(switchIndex)
      end
      if wsCollected and wsCollected.SetActiveWidgetIndex then
        wsCollected:SetActiveWidgetIndex(switchIndex)
      end
      if wsGet and wsGet.SetActiveWidgetIndex then
        wsGet:SetActiveWidgetIndex(switchIndex)
      end
      local txtReward = node.Txt_Reward
      if txtReward and txtReward.SetText then
        if 0 == ItemIndex then
          txtReward:SetText(localText.rewardText or "")
        elseif 1 == ItemIndex then
          txtReward:SetText(localText.truthNode or "\231\156\159\231\155\184")
        else
          txtReward:SetText(string.format("%s", localText.trackConclusion or "\232\191\189\232\184\170\231\187\147\232\174\186"))
        end
      end
      local inputPrompt = node.UMG_InputPrompt
      if inputPrompt then
        if 0 == ItemIndex then
          if inputPrompt.WBPSetText then
            inputPrompt:WBPSetText(localText.inputPromptText or "")
          end
          local dev = _SP.GameSettingSystem:GetCurrentInputDevice()
          local isGamepad = 2 == dev
          if inputPrompt.SetVisibility then
            inputPrompt:SetVisibility(isGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
          end
        elseif inputPrompt.SetVisibility then
          inputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
    else
      ApplyNodePanels(entryWidget, state, N)
    end
    local line = entryWidget.Line
    if line and line.SW_Line and line.SW_Line.SetActiveWidgetIndex then
      local isCompleted = false
      if 0 == ItemIndex then
        isCompleted = state == N.Collected
      else
        isCompleted = state == N.Get
      end
      line.SW_Line:SetActiveWidgetIndex(isCompleted and 0 or 1)
    end
  end
  
  function Cls:BuildNotebookRefreshContext(generation)
    local FDS = self:GetFlowChartDataSystem()
    local L = FDS:GetDetectiveNotebookLayoutConstants()
    local hasHunt = self.CurrentHuntObject ~= nil
    local displayStage = 1
    if hasHunt and self.CurrentHuntObject.GetDisplayStageIndex then
      displayStage = self.CurrentHuntObject:GetDisplayStageIndex()
    end
    if displayStage < 1 then
      displayStage = 1
    end
    local columnVisible = FDS:BuildDetectiveNotebookColumnVisibility(hasHunt, displayStage, L)
    local segCount = self.CurrentHuntObject and self.CurrentHuntObject.GetNotebookDisplaySegmentCount and self.CurrentHuntObject:GetNotebookDisplaySegmentCount() or L.MaxColumnCount
    local phaseCount = math.min(math.max(1, segCount), L.MaxColumnCount)
    return {
      controller = self,
      generation = generation,
      currentStage = self:GetCurrentStage(),
      displayStage = displayStage,
      hasHunt = hasHunt,
      columnVisible = columnVisible,
      phaseCount = phaseCount
    }
  end
  
  function Cls:IsStageColumnRevealDeferred(dataCol)
    local defer = self._DeferStageColumnRevealUntilCommonIn
    return nil ~= defer and dataCol == defer
  end
  
  function Cls:ApplyNotebookMainLayout(Ctx)
    local FDS = self:GetFlowChartDataSystem()
    local Layout = FDS:GetDetectiveNotebookLayoutConstants()
    local colVis = Ctx.columnVisible
    local n = Layout.MaxColumnCount
    local actualCount = Ctx.phaseCount or n
    for col = 1, n do
      local vis
      if col > actualCount then
        vis = false
      elseif 1 == col then
        vis = Ctx.hasHunt
      else
        local dataCol = actualCount - col + 1
        vis = colVis and colVis[dataCol] or false
        if self:IsStageColumnRevealDeferred(dataCol) then
          vis = false
        end
      end
      self:SetBindingVisibility(ColumnRoot(col) .. "_Visibility", vis)
    end
    for panelCol = 1, Layout.MaxColumnCount do
      local RootName = string.format("DetectiveNotebook%02d_NodeConclusion", panelCol)
      local bShowPanel = Ctx.hasHunt and panelCol <= (Ctx.phaseCount or 0)
      self:SetBindingVisibility(RootName .. "_Visibility", bShowPanel)
    end
  end
  
  function Cls:ApplyColumnSlotBoxes(uiCol, cnt)
    local ClueFiveVis = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_HuntSnapshotAssembler").ClueFiveSlotVisibility
    local maxSlots = self:GetFlowChartDataSystem():GetDetectiveNotebookLayoutConstants().MaxEventSlotsPerColumn
    local Vis = ClueFiveVis(math.min(cnt, maxSlots))
    for i = 1, maxSlots do
      self:SetBindingVisibility(string.format("DetectiveNotebook%02d_SizeBox_Event%02d_Visibility", uiCol, i), true == Vis[i])
    end
  end
  
  function Cls:ApplyColumnImgLines(uiCol, cnt, showLines)
    local prefix = string.format("DetectiveNotebook%02d", uiCol)
    if not showLines then
      self:SetBindingVisibility(prefix .. "_Img_Line05_Visibility", false)
      self:SetBindingVisibility(prefix .. "_Img_Line04_Visibility", false)
      self:SetBindingVisibility(prefix .. "_Img_Line03_Visibility", false)
      self:SetBindingVisibility(prefix .. "_Img_Line02_Visibility", false)
      self:SetBindingVisibility(prefix .. "_Img_Line01_Visibility", false)
      self:SetBindingVisibility(prefix .. "_Img_Point_Visibility", false)
      return
    end
    self:SetBindingVisibility(prefix .. "_Img_Line05_Visibility", true)
    self:SetBindingVisibility(prefix .. "_Img_Line04_Visibility", cnt >= 2)
    self:SetBindingVisibility(prefix .. "_Img_Line03_Visibility", cnt >= 2)
    self:SetBindingVisibility(prefix .. "_Img_Line02_Visibility", cnt >= 3)
    self:SetBindingVisibility(prefix .. "_Img_Line01_Visibility", cnt >= 3)
    self:SetBindingVisibility(prefix .. "_Img_Point_Visibility", true)
  end
  
  function Cls:ApplyColumnNavigationContext(uiCol, nodeCount)
    if self:IsFocusBlocked() then
      self._hasPendingNavRefresh = true
      return
    end
    local colWidget = self.WidgetBP and self.WidgetBP[string.format("DetectiveNotebook%02d", uiCol)]
    if colWidget then
      _SP.UIManager:SetNavigationContextId(colWidget, nodeCount, true)
      _SP.Logger.LogFormat("ApplyColumnNavigationContext \229\136\135\230\141\162\230\137\139\230\159\132\228\184\138\228\184\139\230\150\135\229\136\176%d", nodeCount)
    end
  end
  
  function Cls:IsFocusBlocked()
    local ModuleConfig = self.ParentSubModule.SubModuleConfig
    if not ModuleConfig then
      return false
    end
    local BlockFocusList = ModuleConfig.NotebookPresentationBlockFocusList
    if not BlockFocusList then
      return false
    end
    for _, BlockUIConfig in ipairs(BlockFocusList) do
      local SubModuleName = BlockUIConfig.SubModuleName
      local SubModule = self:GetOtherSubModule(SubModuleName)
      if SubModule and SubModule.bIsActive then
        _SP.Logger.Log("Cls:IsFocusBlocked bIsActive")
        return true
      end
    end
    return false
  end
  
  function Cls:RegisterBlockFocusObservers()
    if self._blockFocusObserverList then
      return
    end
    local ModuleConfig = self.ParentSubModule.SubModuleConfig
    local BlockFocusList = ModuleConfig and ModuleConfig.NotebookPresentationBlockFocusList
    if not BlockFocusList then
      return
    end
    local observerList = {}
    for _, BlockUIConfig in ipairs(BlockFocusList) do
      local systemList = _SP.SystemFunctionController:GetSubModuleSystemList(BlockUIConfig.SubModuleName) or {}
      for _, systemFunctionType in ipairs(systemList) do
        local observerHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(systemFunctionType)
        if observerHandle then
          local deActiveBindID = observerHandle:RegisterOnSystemFunctionDeActive(self, self.OnBlockFocusSystemClosed)
          if deActiveBindID and -1 ~= deActiveBindID then
            observerList[#observerList + 1] = {handle = observerHandle, deActiveBindID = deActiveBindID}
          end
          local switchFinishBindID = observerHandle:RegisterOnSystemFunctionSwitchFinish(self, self.OnBlockFocusSystemClosed)
          if switchFinishBindID and -1 ~= switchFinishBindID then
            observerList[#observerList + 1] = {handle = observerHandle, switchFinishBindID = switchFinishBindID}
          end
        end
      end
    end
    self._blockFocusObserverList = observerList
  end
  
  function Cls:UnRegisterBlockFocusObservers()
    if not self._blockFocusObserverList then
      return
    end
    for _, observer in ipairs(self._blockFocusObserverList) do
      if observer.deActiveBindID then
        observer.handle:UnRegisterOnSystemFunctionDeActive(observer.deActiveBindID)
      end
      if observer.switchFinishBindID then
        observer.handle:UnRegisterOnSystemFunctionSwitchFinish(observer.switchFinishBindID)
      end
    end
    self._blockFocusObserverList = nil
  end
  
  function Cls:OnBlockFocusSystemClosed()
    if not self._hasPendingNavRefresh or self.bIsShow ~= true then
      return
    end
    if self:IsFocusBlocked() then
      return
    end
    self._hasPendingNavRefresh = nil
    self:RefreshColumnSlotBoxes()
  end
  
  function Cls:BuildNotebookStageConclusionRows(Ctx)
    local FDS = self:GetFlowChartDataSystem()
    local maxCol = Ctx.phaseCount or FDS:GetDetectiveNotebookColumnCount()
    local Rows = {}
    for stageIdx = 1, maxCol do
      local stageId = FDS:GetPStageIDForDisplayOrder(self.CurrentHuntConfig, stageIdx)
      local isStageCompleted = false
      if self.CurrentHuntObject and 0 ~= stageId then
        isStageCompleted = self.CurrentHuntObject:IsStageCompleted(stageId)
      end
      Rows[#Rows + 1] = {
        stageIndex = stageIdx,
        visible = Ctx.hasHunt and stageIdx <= (Ctx.phaseCount or 0),
        unlocked = Ctx.hasHunt and self:IsStageConclusionUnlocked(stageIdx),
        selected = self:IsEntrySelected("StageConclusion", stageIdx),
        isStageCompleted = isStageCompleted
      }
    end
    return Rows
  end
  
  function Cls:BuildNotebookBossCardPlan(Ctx)
    local FDS = self:GetFlowChartDataSystem()
    local presNid = 0
    if self.CurrentHuntConfig then
      presNid = self:GetBossStagePresentationNodeID()
    end
    local PresClueCfg = self:GetClueConfigByNodeID(presNid)
    local FallbackNameID = self.CurrentHuntUIConfig and self.CurrentHuntUIConfig.NameID or 0
    local NameText = self:GetLocalizedText(PresClueCfg and PresClueCfg.CardNameID or FallbackNameID or 0)
    local Layout = FDS:GetDetectiveNotebookLayoutConstants()
    local colShowShell = Ctx.columnVisible
    local n = Layout.MaxColumnCount
    local actualCount = Ctx.phaseCount or n
    local bBossSelected = self:IsEntrySelected("Boss", 1)
    local bBossKilled = Ctx.hasHunt and 0 ~= presNid and self.CurrentHuntObject and self.CurrentHuntObject:IsNodeCompleted(presNid) or false
    local cols = {}
    for i = 1, n do
      if i > actualCount then
        cols[i] = {
          index = i,
          show = false,
          showHover = false,
          nameText = NameText,
          bossKilled = false
        }
      elseif 1 == i then
        cols[i] = {
          index = i,
          show = Ctx.hasHunt,
          showHover = Ctx.hasHunt and bBossSelected,
          nameText = NameText,
          bossKilled = bBossKilled
        }
      else
        local dataCol = actualCount - i + 1
        local show = colShowShell and colShowShell[dataCol] or false
        if self:IsStageColumnRevealDeferred(dataCol) then
          show = false
        end
        cols[i] = {
          index = i,
          show = show,
          showHover = show and bBossSelected,
          nameText = NameText,
          bossKilled = show and bBossKilled
        }
      end
    end
    return {columns = cols}
  end
  
  function Cls:ComputeNotebookProgressRibbonListSlotCount()
    local L = self:GetFlowChartDataSystem():GetDetectiveNotebookLayoutConstants()
    local HuntObject = self.CurrentHuntObject
    if not HuntObject or not HuntObject.GetNotebookDisplaySegmentCount then
      return 0
    end
    local seg = HuntObject:GetNotebookDisplaySegmentCount()
    if seg <= 0 then
      return 0
    end
    local lo = L.ProgressRibbonStageDrivenMinSlots
    local hi = L.ProgressRibbonStageDrivenMaxSlots
    local count = seg + 1
    return math.max(lo, math.min(hi, count))
  end
  
  function Cls:BuildNotebookProgressAreaPlan(Ctx)
    local has = Ctx.hasHunt
    local RibbonSlots = has and self:ComputeNotebookProgressRibbonListSlotCount() or 0
    return {
      hasHunt = has,
      ribbonListItemCount = RibbonSlots,
      changeBtnVisible = has,
      displayStage = Ctx.displayStage or 1,
      phaseCount = Ctx.phaseCount or 1
    }
  end
  
  function Cls:ApplyNotebookStaticTextsFromLocalization()
    local Ui = self:GetFlowChartDataSystem():GetDetectiveNotebookUiConstants()
    local root = self.WidgetBP
    local T1 = self:GetLocalizedText(Ui.Text_SystemTitle)
    local T2 = self:GetLocalizedText(Ui.Text_EmptyPlaceholder)
    local T3 = self:GetLocalizedText(Ui.Text_InfoButton)
    local T4 = self:GetLocalizedText(1831100014)
    if root then
      local topTitle = root.UMG_Common_Top and root.UMG_Common_Top.WBP_Common_Title and root.UMG_Common_Top.WBP_Common_Title.Txt_System
      if topTitle and topTitle.SetText then
        topTitle:SetText(T1)
      else
        self:SetBindingProperty("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", T1)
      end
      local emptyTips = root.UMG_Common_EmptyPlaceHolder and root.UMG_Common_EmptyPlaceHolder.TextBlock_NoItemTips
      if emptyTips and emptyTips.SetText then
        emptyTips:SetText(T2)
      else
        self:SetBindingProperty("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", T2)
      end
      local btnInfo = root.Btn_Click and root.Btn_Click.Text_Info
      if btnInfo and btnInfo.SetText then
        btnInfo:SetText(T3)
      else
        self:SetBindingProperty("Btn_Click_Text_Info_Text", T3)
      end
      local textTitle = root.Text_Title
      if textTitle and textTitle.SetText then
        textTitle:SetText(T4)
      else
        self:SetBindingProperty("Text_Title_Text", T4)
      end
    else
      self:SetBindingProperty("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", T1)
      self:SetBindingProperty("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", T2)
      self:SetBindingProperty("Btn_Click_Text_Info_Text", T3)
      self:SetBindingProperty("Text_Title_Text", T4)
    end
  end
  
  function Cls:ApplyNotebookBossColumnTitles(bossTitle)
    for _, Prefix in ipairs(self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()) do
      SetBossNameForPrefix(self, Prefix, bossTitle)
    end
  end
  
  local BossBuffListHostVisible = UE.ESlateVisibility.SelfHitTestInvisible
  local BossBuffListHostHidden = UE.ESlateVisibility.Collapsed
  
  function Cls:_GetBossBuffIconListWidgetFalliblePaths()
    local Root = self.WidgetBP
    if not Root then
      return nil
    end
    if Root.UMG_HuntFlowUI_BossAvatar and Root.UMG_HuntFlowUI_BossAvatar.UniFallView_BuffIcon then
      return Root.UMG_HuntFlowUI_BossAvatar.UniFallView_BuffIcon
    end
    if Root.UniFallView_BuffIcon then
      return Root.UniFallView_BuffIcon
    end
    if Root.UMG_HuntFlowUI_BossAvatar_UniFallView_BuffIcon then
      return Root.UMG_HuntFlowUI_BossAvatar_UniFallView_BuffIcon
    end
    return nil
  end
  
  function Cls:GetEventPrefix(EventID)
    return self:GetFlowChartDataSystem():GetDetectiveNotebookEventWidgetPrefix(self, EventID)
  end
  
  function Cls:GetStageConclusionPrefix(StageIndex)
    return string.format("DetectiveNotebook%02d_NodeConclusion", StageIndex)
  end
  
  function Cls:RevealStageColumnAfterAdvance(dataStageIdx)
    if not dataStageIdx then
      return
    end
    self:RefreshSectionVisibility()
    self:RefreshColumnSlotBoxes()
    self:PhaseRowsRefreshAllColumnPanels()
    self:ApplyBossAvatar()
    local CfgMap = self.NotebookFlowChartEventConfig
    if CfgMap and self.RefreshEventItem then
      for EventID, Cfg in pairs(CfgMap) do
        if Cfg and Cfg.Column == dataStageIdx then
          self:RefreshEventItem(EventID)
        end
      end
    end
  end
  
  function Cls:RunStageAdvanceFollowUp(newStage)
    if not newStage then
      return
    end
    if not (self.WidgetBP and self.WidgetBP:IsValid()) or not self.CurrentHuntObject then
      return
    end
    self._DeferStageColumnRevealUntilCommonIn = nil
    self:RefreshAllConclusionItems()
    self:RevealStageColumnAfterAdvance(newStage)
    self:PlayStageColumnCommonIn(newStage)
    self:FocusDragNext(true, 0.3)
  end
  
  function Cls:PlayStageConclusionUnlockAnim(umgCol, newStage)
    local prefix = self:GetStageConclusionPrefix(umgCol)
    local conclusionWidget = ResolveHostPrefixWidget(self, prefix)
    if not conclusionWidget or not GetWidgetAnim(conclusionWidget, "UnlockAnim") then
      self:RunStageAdvanceFollowUp(newStage)
      return
    end
    if not self.PlayUserWidgetAnimation then
      PlayNamedAnimForward(conclusionWidget, "UnlockAnim")
      self:RunStageAdvanceFollowUp(newStage)
      return
    end
    local ok = self:PlayUserWidgetAnimation({
      WidgetBP = conclusionWidget,
      MainWidget = self.WidgetBP,
      AnimationName = "UnlockAnim",
      LuaObject = self,
      Callback = function(host, stageIdx)
        host:RunStageAdvanceFollowUp(stageIdx)
      end,
      CallbackParams = {newStage},
      AnimationParams = {NumLoopsToPlay = 1, PlayMode = 0}
    })
    if true ~= ok then
      self:RunStageAdvanceFollowUp(newStage)
    end
  end
  
  function Cls:PlayStageColumnCommonIn(dataStageIdx)
    PlayNamedAnimForward(ResolveStageColumnWidget(self, dataStageIdx), "Common_In")
  end
  
  function Cls:ApplyStageConclusionRow(Row)
    local FDS = self:GetFlowChartDataSystem()
    local maxCol = FDS:GetDetectiveNotebookColumnCount()
    if self.CurrentHuntObject and self.CurrentHuntObject.GetNotebookDisplaySegmentCount then
      local segCount = self.CurrentHuntObject:GetNotebookDisplaySegmentCount()
      if segCount > 0 then
        maxCol = math.min(segCount, maxCol)
      end
    end
    local umgCol = maxCol - Row.stageIndex + 1
    local Prefix = self:GetStageConclusionPrefix(umgCol)
    self._StageConclusionRows = self._StageConclusionRows or {}
    self._StageConclusionRows[umgCol] = Row
    if self:IsStageColumnRevealDeferred(Row.stageIndex) then
      local colPrefix = string.format("DetectiveNotebook%02d", umgCol)
      self:SetBindingVisibility(Prefix .. "_Visibility", false)
      self:SetBindingVisibility(colPrefix .. "_WidgetSwitcher_Node_Visibility", false)
      self:SetBindingProperty(Prefix .. "_Btn_GamePad_Click_Visibility", UE.ESlateVisibility.Collapsed)
      return
    end
    self:SetBindingVisibility(Prefix .. "_Visibility", Row.visible)
    self:SetBindingProperty(Prefix .. "_Btn_GamePad_Click_Visibility", ResolveGamePadBtnVisibility(Row.visible, 2 == _SP.GameSettingSystem:GetCurrentInputDevice()))
    self:SetBindingVisibility(Prefix .. "_Overlay_Hover_Visibility", false)
    self:SetBindingVisibility(Prefix .. "_Img_Selected_Visibility", Row.visible and Row.selected)
    self:SetBindingProperty(Prefix .. "_Btn_Click_bIsEnabled", Row.visible and Row.isStageCompleted)
    if Row.visible then
      if not Row.isStageCompleted then
        self:SetBindingVisibility(Prefix .. "_Overlay_Empty_Visibility", true)
        self:SetBindingVisibility(Prefix .. "_Overlay_Normal_Visibility", false)
        self:SetBindingVisibility(Prefix .. "_Overlay_NotActivated_Visibility", false)
      else
        local isCurrentStage = Row.stageIndex == (self.RuntimeCurrentStage or 1)
        self:SetBindingVisibility(Prefix .. "_Overlay_Empty_Visibility", isCurrentStage)
        self:SetBindingVisibility(Prefix .. "_Overlay_Normal_Visibility", not isCurrentStage)
        self:SetBindingVisibility(Prefix .. "_Overlay_NotActivated_Visibility", isCurrentStage)
      end
    end
    local colPrefix = string.format("DetectiveNotebook%02d", umgCol)
    local isBossCol = 1 == umgCol
    self:SetBindingVisibility(colPrefix .. "_WidgetSwitcher_Node_Visibility", Row.visible and (isBossCol or Row.unlocked))
  end
  
  function Cls:ApplyStageConclusionRows(Rows)
    for i = 1, #Rows do
      self:ApplyStageConclusionRow(Rows[i])
    end
  end
  
  function Cls:ApplyStageConclusionItem(StageIndex)
    local Snap = self:BuildNotebookRefreshContext(self.NotebookRefreshGeneration or 0)
    local Rows = self:BuildNotebookStageConclusionRows(Snap)
    for i = 1, #Rows do
      if Rows[i].stageIndex == StageIndex then
        self:ApplyStageConclusionRow(Rows[i])
        break
      end
    end
  end
  
  function Cls:ApplyBossCardPlan(Plan)
    if not self.WidgetBinding then
      return
    end
    self._BossCardPlan = Plan
    local isGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
    local Prefs = self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()
    for i = 1, #Plan.columns do
      local Col = Plan.columns[i]
      local Prefix = Prefs[Col.index]
      if Prefix then
        self:SetBindingVisibility(Prefix .. "_Visibility", Col.show)
        self:SetBindingVisibility(Prefix .. "_Overlay_Hover_Visibility", Col.showHover)
        self:SetBindingProperty(Prefix .. "_Btn_Click_bIsEnabled", Col.show)
        self:SetBindingProperty(Prefix .. "_Btn_GamePad_Click_Visibility", ResolveGamePadBtnVisibility(Col.show, isGamepad))
        self:SetBindingVisibility(Prefix .. "_Overlay_NormalName_Visibility", Col.show and not Col.bossKilled)
        self:SetBindingVisibility(Prefix .. "_Overlay_KilledName_Visibility", Col.show and Col.bossKilled)
        self:SetBindingVisibility(Prefix .. "_Overlay_Killed_Visibility", Col.show and Col.bossKilled)
        self:SetBindingVisibility(Prefix .. "_CP_Killed_Visibility", Col.show and Col.bossKilled)
        SetBossNameForPrefix(self, Prefix, Col.nameText)
      end
    end
  end
  
  function Cls:RefreshGamePadBtnVisibility()
    if not self.WidgetBinding then
      return
    end
    local isGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
    local Prefs = self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()
    local Plan = self._BossCardPlan
    for i = 1, #Prefs do
      local Col = Plan and Plan.columns[i]
      self:SetBindingProperty(Prefs[i] .. "_Btn_GamePad_Click_Visibility", ResolveGamePadBtnVisibility(nil ~= Col and Col.show, isGamepad))
    end
    local maxCol = self:GetFlowChartDataSystem():GetDetectiveNotebookColumnCount()
    for umgCol = 1, maxCol do
      local Row = self._StageConclusionRows and self._StageConclusionRows[umgCol]
      local bShow = nil ~= Row and Row.visible and not self:IsStageColumnRevealDeferred(Row.stageIndex)
      self:SetBindingProperty(self:GetStageConclusionPrefix(umgCol) .. "_Btn_GamePad_Click_Visibility", ResolveGamePadBtnVisibility(bShow, isGamepad))
    end
  end
  
  function Cls:FocusDragAtGamePadBtnCol(uiCol)
    if not self.CurrentHuntObject or not self.WidgetBP then
      return
    end
    self:FocusDragAtDataStage(self:GetNotebookActualColumnCount() - uiCol + 1, true)
  end
  
  function Cls:HandleBossGamePadClicked(uiCol)
    self:FocusDragAtGamePadBtnCol(uiCol)
  end
  
  function Cls:HandleStageConclusionGamePadClicked(uiCol)
    _SP.Logger.LogFormat("HandleStageConclusionGamePadClicked uiCol=%d", uiCol)
    self:FocusDragAtGamePadBtnCol(uiCol)
  end
  
  function Cls:ApplyProgressAreaPlan(Plan)
    if not self.WidgetBinding then
      return
    end
    local visVisible = UE.ESlateVisibility.Visible
    local visCollapsed = UE.ESlateVisibility.Collapsed
    self:SetBindingVisibility("UniFallView_ProgressNode_Visibility", Plan.hasHunt)
    self:SetBindingVisibility("Img_ProgressUp_Visibility", Plan.hasHunt)
    self:SetBindingVisibility("Img_ProgressDown_Visibility", Plan.hasHunt)
    self:SetBindingVisibility("Btn_ChangeNew_Text_Collect_Visibility", Plan.hasHunt)
    self:SetBindingVisibility("Btn_ChangeNew_Text_Progress_Visibility", Plan.hasHunt)
    if Plan.hasHunt then
      local CompletedCount, TotalCount = self:GetHuntProgressCounts()
      local completedText = self:GetLocalizedText(1863000005)
      self:SetBindingProperty("Btn_ChangeNew_Text_Collect_Text", string.format("%s %d/%d", completedText, CompletedCount, TotalCount))
      local Ui = self:GetFlowChartDataSystem():GetDetectiveNotebookUiConstants()
      local progressPrefix = self:GetLocalizedText(Ui.Text_ProgressPrefix)
      self:SetBindingProperty("Btn_ChangeNew_Text_Progress_Text", string.format("%s", progressPrefix))
    end
    self:ApplyProgressRibbonAfterList(Plan)
    local changeVis = Plan.changeBtnVisible and visVisible or visCollapsed
    self:SetBindingProperty("Btn_ChangeNew_Visibility", changeVis)
    self:SetBindingProperty("Btn_ChangeNew_Btn_Change_Visibility", changeVis)
  end
  
  function Cls:ApplyProgressRibbonAfterList(Plan)
    if not self.WidgetBP then
      return
    end
    local List = self.WidgetBP.UniFallView_ProgressNode
    if List then
      if Plan.hasHunt then
        self:RegisterProgressRibbonDelegates()
        self:SetListItemCount(List, Plan.ribbonListItemCount)
        self:RefreshProgressRibbonEntryWidgets(List)
      else
        self:UnRegisterProgressRibbonDelegates()
        self:SetListItemCount(List, 0)
      end
    end
  end
  
  function Cls:RefreshSectionVisibility(OptionalCtx)
    local Ctx = OptionalCtx
    Ctx = Ctx or self:BuildNotebookRefreshContext(self.NotebookRefreshGeneration or 0)
    self:ApplyNotebookMainLayout(Ctx)
  end
  
  function Cls:RefreshStaticText()
    local BossTitle = self:GetLocalizedText(self.CurrentHuntUIConfig and self.CurrentHuntUIConfig.NameID or 0)
    self:ApplyNotebookBossColumnTitles(BossTitle)
  end
  
  function Cls:SetStaticText()
    self:ApplyNotebookStaticTextsFromLocalization()
  end
  
  function Cls:_RibbonNormalState(ItemIndex, slotCount)
    local fds = self:GetFlowChartDataSystem()
    local N = fds:GetDetectiveNotebookNodeDisplayState()
    local CurrentStage = self:GetCurrentStage()
    local L = fds:GetDetectiveNotebookLayoutConstants()
    local segIndex = slotCount - ItemIndex
    local colMin = L.DisplayShowColumnMinStage
    local segThreshold = colMin and colMin[segIndex] or segIndex
    local segCount = self.CurrentHuntObject and self.CurrentHuntObject.GetNotebookDisplaySegmentCount and self.CurrentHuntObject:GetNotebookDisplaySegmentCount() or 1
    if CurrentStage > segThreshold then
      return N.Get
    end
    if CurrentStage == segThreshold and CurrentStage <= segCount then
      if self.CurrentHuntObject and self.CurrentHuntObject:IsCurStageCompleted() then
        return N.Collected
      end
      return N.Lock
    end
    return N.Lock
  end
  
  function Cls:GetProgressRibbonEntryNodeDisplayState(ItemIndex)
    local fds = self:GetFlowChartDataSystem()
    local L = fds:GetDetectiveNotebookLayoutConstants()
    local N = fds:GetDetectiveNotebookNodeDisplayState()
    local slotCount = self:ComputeNotebookProgressRibbonListSlotCount()
    if ItemIndex < 0 or ItemIndex >= slotCount then
      return N.Lock
    end
    if ItemIndex == L.ProgressRibbonEntryReward then
      return MapRewardState(N, self:GetRewardNodeState())
    end
    if ItemIndex == L.ProgressRibbonEntryTruth then
      return MapProgressOrTruthState(N, self:GetTruthNodeState())
    end
    return self:_RibbonNormalState(ItemIndex, slotCount)
  end
  
  function Cls:_ApplyRibbonEntryState(EntryWidget, nodeDisplayState, ItemIndex, slotCount)
    if not EntryWidget then
      return
    end
    local N = self:GetFlowChartDataSystem():GetDetectiveNotebookNodeDisplayState()
    local Ui = self:GetFlowChartDataSystem():GetDetectiveNotebookUiConstants()
    local localText = {
      trackConclusion = self:GetLocalizedText(Ui.Text_TrackConclusion),
      truthNode = self:GetLocalizedText(Ui.Text_TruthNode),
      rewardText = self:GetLocalizedText(1831100008),
      inputPromptText = self:GetLocalizedText(1000001025)
    }
    ApplyRibbonEntryState(EntryWidget, nodeDisplayState, N, ItemIndex, slotCount, localText)
  end
  
  function Cls:RegisterProgressRibbonDelegates()
    local List = self.WidgetBP and self.WidgetBP.UniFallView_ProgressNode
    if not List or self._ProgressRibbonEntryInitHandle ~= nil or not List.BP_OnEntryInitialized then
      return
    end
    self._ProgressRibbonEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(List.BP_OnEntryInitialized, self, self.OnProgressRibbonEntryInitialized)
  end
  
  function Cls:UnRegisterProgressRibbonDelegates()
    if self._ProgressRibbonEntryInitHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ProgressRibbonEntryInitHandle)
      self._ProgressRibbonEntryInitHandle = nil
    end
    self:UnBindAllProgressRibbonEntryClicks()
  end
  
  function Cls:OnProgressRibbonEntryInitialized(DelegateID, ItemIndex, EntryWidget)
    local slotCount = self:ComputeNotebookProgressRibbonListSlotCount()
    self:_ApplyRibbonEntryState(EntryWidget, self:GetProgressRibbonEntryNodeDisplayState(ItemIndex), ItemIndex, slotCount)
    self:BindProgressRibbonEntryClick(EntryWidget, ItemIndex)
  end
  
  function Cls:RefreshProgressRibbonEntryWidgets(List)
    if not List then
      return
    end
    local RibbonCount = self:ComputeNotebookProgressRibbonListSlotCount()
    for slot = 0, RibbonCount - 1 do
      local Entry = self:GetEntryWidget(List, slot)
      if Entry then
        self:_ApplyRibbonEntryState(Entry, self:GetProgressRibbonEntryNodeDisplayState(slot), slot, RibbonCount)
        self:BindProgressRibbonEntryClick(Entry, slot)
      end
    end
  end
  
  function Cls:RefreshProgressAreaInputPrompts()
    if not self.WidgetBP then
      return
    end
    local List = self.WidgetBP.UniFallView_ProgressNode
    if not List then
      return
    end
    local dev = _SP.GameSettingSystem:GetCurrentInputDevice()
    local isGamepad = 2 == dev
    local vis = isGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    local Entry = self:GetEntryWidget(List, 0)
    if Entry then
      local node = Entry.Node
      if node then
        local inputPrompt = node.UMG_InputPrompt
        if inputPrompt and inputPrompt.SetVisibility then
          inputPrompt:SetVisibility(vis)
        end
      end
    end
  end
  
  function Cls:GetHuntProgressCounts()
    local HuntModule = self:GetHuntModule()
    if not HuntModule then
      return 0, 0
    end
    local HuntObjects = HuntModule:GetAllHuntObjects()
    local totalCount = 0
    local completedCount = 0
    for _, HuntObj in pairs(HuntObjects) do
      totalCount = totalCount + 1
      if HuntObj.IsCompleted and HuntObj:IsCompleted() then
        completedCount = completedCount + 1
      end
    end
    return completedCount, totalCount
  end
  
  function Cls:ApplyProgressArea()
    if not self.WidgetBinding then
      return
    end
    local Snap = self:BuildNotebookRefreshContext(self.NotebookRefreshGeneration or 0)
    local Plan = self:BuildNotebookProgressAreaPlan(Snap)
    self:ApplyProgressAreaPlan(Plan)
  end
  
  function Cls:RefreshColumnSlotBoxes()
    if not self.WidgetBinding then
      return
    end
    local FDS = self:GetFlowChartDataSystem()
    local Layout = FDS:GetDetectiveNotebookLayoutConstants()
    local n = Layout.MaxColumnCount
    local segCount = self.CurrentHuntObject and self.CurrentHuntObject.GetNotebookDisplaySegmentCount and self.CurrentHuntObject:GetNotebookDisplaySegmentCount() or n
    local actualCount = math.min(math.max(1, segCount), n)
    local displayStage = self.CurrentHuntObject and self.CurrentHuntObject.GetDisplayStageIndex and self.CurrentHuntObject:GetDisplayStageIndex() or 1
    local clueCountByDataCol = {}
    for EventID, NodeID in pairs(self.EventSlotNodeMap or {}) do
      local Cfg = self.NotebookFlowChartEventConfig and self.NotebookFlowChartEventConfig[EventID]
      if Cfg and Cfg.Column and NodeID and 0 ~= NodeID then
        local dc = Cfg.Column
        clueCountByDataCol[dc] = (clueCountByDataCol[dc] or 0) + 1
      end
    end
    for uiCol = 1, n do
      if actualCount < uiCol then
        self:ApplyColumnSlotBoxes(uiCol, 0)
        self:ApplyColumnImgLines(uiCol, 0, false)
        self:ApplyColumnNavigationContext(uiCol, 1)
      else
        local dataCol = actualCount - uiCol + 1
        if self:IsStageColumnRevealDeferred(dataCol) then
          self:ApplyColumnSlotBoxes(uiCol, 0)
          self:ApplyColumnImgLines(uiCol, 0, false)
          self:ApplyColumnNavigationContext(uiCol, 1)
        else
          local cnt = math.min(clueCountByDataCol[dataCol] or 0, Layout.MaxEventSlotsPerColumn)
          self:ApplyColumnSlotBoxes(uiCol, cnt)
          self:ApplyColumnNavigationContext(uiCol, cnt)
          self:ApplyColumnImgLines(uiCol, cnt, dataCol > 1 and displayStage >= dataCol)
        end
      end
    end
  end
  
  function Cls:PhaseRowsRefreshAllColumnPanels()
    local Block_PhaseRows = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_Block_PhaseRows")
    Block_PhaseRows.RefreshAllColumnPanels(self)
  end
  
  function Cls:ApplyRewardNode()
    if not self.WidgetBinding then
      return
    end
    local Snap = self:BuildNotebookRefreshContext(self.NotebookRefreshGeneration or 0)
    local Plan = self:BuildNotebookProgressAreaPlan(Snap)
    local changeVis = Plan.changeBtnVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
    self:SetBindingProperty("Btn_ChangeNew_Visibility", changeVis)
    self:SetBindingProperty("Btn_ChangeNew_Btn_Change_Visibility", changeVis)
  end
  
  function Cls:ApplyBossAvatar()
    if not self.WidgetBinding then
      return
    end
    local Snap = self:BuildNotebookRefreshContext(self.NotebookRefreshGeneration or 0)
    local Plan = self:BuildNotebookBossCardPlan(Snap)
    self:ApplyBossCardPlan(Plan)
    self:RefreshBossAvatarIcon()
    self:RefreshBossBuffIconList()
  end
  
  function Cls:_GetBossAvatarIconWidget(Index)
    local Root = self.WidgetBP
    if not Root then
      return nil
    end
    local Prefixes = self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()
    local flat = Prefixes[Index]
    return ResolveBossAvatarBlock(Root, flat)
  end
  
  function Cls:_SetBossBuffListHostVisibility(Index, bShow)
    local Root = self.WidgetBP
    if not Root then
      return
    end
    local Prefixes = self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()
    local flat = Prefixes[Index]
    local BossBlock = ResolveBossAvatarBlock(Root, flat)
    local W = BossBlock and BossBlock.Overlay_BuffIcon
    if W and W.SetVisibility then
      W:SetVisibility(bShow and BossBuffListHostVisible or BossBuffListHostHidden)
    end
  end
  
  function Cls:SetBossAvatarTexture(WidgetBP, Parameter, Texture)
    if WidgetBP then
      local imageMaterial = WidgetBP:GetDynamicMaterial()
      if imageMaterial and Texture then
        imageMaterial:SetTextureParameterValue(Parameter, Texture)
      end
    end
  end
  
  function Cls:_ApplyBossAvatarTexturesToAll(Texture, ColorIdx)
    local Prefs = self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()
    for Index = 1, #Prefs do
      local AvatarWidget = self:_GetBossAvatarIconWidget(Index)
      if AvatarWidget then
        self:InitHuntOrFullBodyMaterial(AvatarWidget, Texture)
        local AvatarColor = AvatarWidget.AvatarColor
        if AvatarColor and AvatarColor[ColorIdx] then
          AvatarWidget.Icon_Avatar:SetColorAndOpacity(AvatarColor[ColorIdx])
        end
      end
    end
  end
  
  function Cls:InitHuntOrFullBodyMaterial(AvatarWidget, Texture)
    if not self.CurrentHuntUIConfig then
      _SP.Logger.LogWarn("lt_BW_HPUI_DN_NotebookPresentaton:InitHuntOrFullBodyMaterial CurrentHuntUIConfig is nil ")
      return
    end
    if AvatarWidget.AvatarBustBodyMaterialList and AvatarWidget.AvatarFullBodyMaterialList then
      local DecorationIsShow = self.CurrentHuntUIConfig.DecorationIsShow
      local AvatarMaterialList
      if DecorationIsShow then
        AvatarMaterialList = AvatarWidget.AvatarFullBodyMaterialList
      else
        AvatarMaterialList = AvatarWidget.AvatarBustBodyMaterialList
      end
      local AvatarIconDynamicMaterial = AvatarMaterialList:Get(1)
      if AvatarIconDynamicMaterial then
        AvatarWidget.Icon_Avatar:SetBrushFromMaterial(AvatarIconDynamicMaterial)
        self:SetBossAvatarTexture(AvatarWidget.Icon_Avatar, "BaseColorTexture", Texture)
      end
      local AvatarBgDynamicMaterial = AvatarMaterialList:Get(2)
      if AvatarBgDynamicMaterial then
        AvatarWidget.Icon_AvatarBg:SetBrushFromMaterial(AvatarBgDynamicMaterial)
        self:SetBossAvatarTexture(AvatarWidget.Icon_AvatarBg, "MaskTexture", Texture)
      end
      local AvatarBgDynamicMaterial = AvatarMaterialList:Get(3)
      if AvatarBgDynamicMaterial then
        AvatarWidget.Icon_FocusBg:SetBrushFromMaterial(AvatarBgDynamicMaterial)
        self:SetBossAvatarTexture(AvatarWidget.Icon_FocusBg, "BaseColorTexture", Texture)
      end
    end
  end
  
  function Cls:RefreshBossAvatarIcon()
    local IconPath = self.CurrentHuntUIConfig and self.CurrentHuntUIConfig.HuntIconPath or ""
    local bShow = self.CurrentHuntObject ~= nil
    local bBossKilled = false
    if bShow then
      local presNid = self.CurrentHuntConfig and self:GetBossStagePresentationNodeID() or 0
      bBossKilled = 0 ~= presNid and self.CurrentHuntObject:IsNodeCompleted(presNid) or false
    end
    local ColorIdx = bBossKilled and 2 or 1
    if not bShow or "" == IconPath then
      self._BossAvatarIconLoadSeq = (self._BossAvatarIconLoadSeq or 0) + 1
      self.BossAvatarIconPath = ""
      self.BossAvatarIconAppliedPath = ""
      self:_ApplyBossAvatarTexturesToAll(nil, ColorIdx)
      return
    end
    self.BossAvatarIconPath = IconPath
    if self.BossAvatarIconAppliedPath == IconPath then
      return
    end
    self:_ApplyBossAvatarTexturesToAll(nil, ColorIdx)
    self._BossAvatarIconLoadSeq = (self._BossAvatarIconLoadSeq or 0) + 1
    local Seq = self._BossAvatarIconLoadSeq
    self._BossAvatarIconLoadHandle = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnNewBossAvatarIconsLoadFinished, {IconPath, Seq}, "BigWorld")
  end
  
  function Cls:OnNewBossAvatarIconsLoadFinished(Handle, Texture, IconPath, Seq)
    if Handle == self._BossAvatarIconLoadHandle then
      self._BossAvatarIconLoadHandle = nil
    end
    if Seq ~= self._BossAvatarIconLoadSeq then
      return
    end
    if not Texture or self.BossAvatarIconPath ~= IconPath then
      return
    end
    self.BossAvatarIconAppliedPath = IconPath
    local bBossKilled = false
    if self.CurrentHuntObject then
      local presNid = self.CurrentHuntConfig and self:GetBossStagePresentationNodeID() or 0
      bBossKilled = 0 ~= presNid and self.CurrentHuntObject:IsNodeCompleted(presNid) or false
    end
    local ColorIdx = bBossKilled and 2 or 1
    self:_ApplyBossAvatarTexturesToAll(Texture, ColorIdx)
  end
  
  function Cls:GetBossBuffIconListWidget()
    local Root = self.WidgetBP
    if not Root then
      return self:_GetBossBuffIconListWidgetFalliblePaths()
    end
    local Prefixes = self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()
    for Index = 1, #Prefixes do
      local BossBlock = ResolveBossAvatarBlock(Root, Prefixes[Index])
      if BossBlock and BossBlock.UniFallView_BuffIcon then
        return BossBlock.UniFallView_BuffIcon
      end
    end
    return self:_GetBossBuffIconListWidgetFalliblePaths()
  end
  
  function Cls:RefreshBossBuffIconList()
    local bVisible = self.CurrentHuntObject ~= nil
    local ListWidget = self:GetBossBuffIconListWidget()
    local Prefixes = self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()
    if not bVisible or not ListWidget then
      self.BossBuffIconList = {}
      for Index = 1, #Prefixes do
        self:_SetBossBuffListHostVisibility(Index, false)
      end
      self:UnRegisterBossBuffDelegates()
      if ListWidget then
        self:SetListItemCount(ListWidget, 0)
      end
      return
    end
    self.BossBuffIconList = self:CollectBossBuffIconPathList()
    local Count = #self.BossBuffIconList
    for Index = 1, #Prefixes do
      self:_SetBossBuffListHostVisibility(Index, Count > 0)
    end
    self:RegisterBossBuffDelegates()
    self:SetListItemCount(ListWidget, Count)
  end
  
  function Cls:ApplyEntrySelectedVisual(EntryData, bSelected)
    if not EntryData then
      return
    end
    if EntryData.Type == "Event" then
      local Prefix = self:GetEventPrefix(EntryData.Id)
      self:SetBindingVisibility(Prefix .. "_Img_Selected_Visibility", bSelected)
      self:SetBindingVisibility(Prefix .. "_Overlay_Hover_Visibility", false)
      ApplySelectedByPrefix(self, Prefix, bSelected)
      return
    end
    if EntryData.Type == "StageConclusion" then
      local Prefix = self:GetStageConclusionPrefix(EntryData.Id)
      self:SetBindingVisibility(Prefix .. "_Img_Selected_Visibility", bSelected)
      self:SetBindingVisibility(Prefix .. "_Overlay_Hover_Visibility", false)
      ApplySelectedByPrefix(self, Prefix, bSelected)
      return
    end
    if EntryData.Type == "Boss" then
      local Prefs = self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()
      for Index = 1, #Prefs do
        local Prefix = Prefs[Index]
        self:SetBindingVisibility(Prefix .. "_Img_Selected_Visibility", bSelected)
        self:SetBindingVisibility(Prefix .. "_Overlay_Hover_Visibility", false)
        ApplySelectedByPrefix(self, Prefix, bSelected)
      end
    end
  end
  
  function Cls:ApplyAsyncIconLoad(Kind, Key, BindingName, IconPath, bCanShow)
    if not (bCanShow and IconPath) or "" == IconPath then
      self._EventIconLoadSeqByKey = self._EventIconLoadSeqByKey or {}
      self._EventIconLoadSeqByKey[Key] = (self._EventIconLoadSeqByKey[Key] or 0) + 1
      self.EventIconPathMap[Key] = ""
      self.EventIconAppliedPathMap[Key] = ""
      self:SetBindingProperty(BindingName, nil)
      return
    end
    if self.EventIconAppliedPathMap[Key] == IconPath and self.EventIconPathMap[Key] == IconPath then
      return
    end
    self.EventIconPathMap[Key] = IconPath
    self._EventIconLoadSeqByKey = self._EventIconLoadSeqByKey or {}
    self._EventIconLoadSeqByKey[Key] = (self._EventIconLoadSeqByKey[Key] or 0) + 1
    local LoadSeq = self._EventIconLoadSeqByKey[Key]
    self:SetBindingProperty(BindingName, nil)
    self._EventIconLoadHandleByKey = self._EventIconLoadHandleByKey or {}
    local oldHandle = self._EventIconLoadHandleByKey[Key]
    if oldHandle then
      _SP.LoadManager:ReleaseLoadHandle(oldHandle)
    end
    self._EventIconLoadHandleByKey[Key] = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnLoadAsyncIconFinished, {
      Kind,
      Key,
      IconPath,
      BindingName,
      LoadSeq
    }, "BigWorld")
  end
  
  function Cls:OnLoadAsyncIconFinished(Handle, Texture, Kind, Key, IconPath, BindingName, LoadSeq)
    if self._EventIconLoadHandleByKey and self._EventIconLoadHandleByKey[Key] == Handle then
      self._EventIconLoadHandleByKey[Key] = nil
    end
    if nil ~= LoadSeq then
      local Expect = self._EventIconLoadSeqByKey and self._EventIconLoadSeqByKey[Key]
      if Expect ~= LoadSeq then
        return
      end
    end
    if not Texture or not BindingName then
      return
    end
    if self.EventIconPathMap[Key] ~= IconPath then
      return
    end
    self.EventIconAppliedPathMap[Key] = IconPath
    self:SetBindingProperty(BindingName, Texture)
  end
  
  function Cls:FocusDragPanelAtWidget(targetWidget, bInterp, offsetY)
    if not self.WidgetBP or not self.WidgetBP:IsValid() then
      return false
    end
    local drag = self.WidgetBP.DragPanel_Node
    if not (drag and self.CurrentHuntObject) or nil == offsetY then
      return false
    end
    return drag:SetTargetOffset(UE.FVector2D(0, offsetY), false == bInterp)
  end
  
  function Cls:FocusDragAtDataStage(dataStageIdx, bInterp)
    local colCap = self:GetNotebookActualColumnCount()
    if colCap < 1 then
      return false
    end
    local stage = math.max(1, math.min(dataStageIdx or 1, colCap))
    local umgCol = colCap - stage + 1
    local offsetY = (STAGE_Y_OFFSETS[colCap] or {})[umgCol]
    return self:FocusDragPanelAtWidget(nil, bInterp, offsetY)
  end
  
  function Cls:FocusDragAtBoss(bInterp)
    local colCap = self:GetNotebookActualColumnCount()
    if colCap < 1 then
      return false
    end
    local offsetY = (STAGE_Y_OFFSETS[colCap] or {})[1]
    return self:FocusDragPanelAtWidget(nil, bInterp, offsetY)
  end
  
  function Cls:IsNotebookAtBossDisplayStage()
    local colCap = self:GetNotebookActualColumnCount()
    if colCap < 1 then
      return true
    end
    local current = self:GetCurrentStage() or 1
    return colCap <= current
  end
  
  function Cls:FocusDrag(bInterp)
    return self:FocusDragAtDataStage(self:GetCurrentStage(), bInterp)
  end
  
  function Cls:CancelFocusDragTick()
    if self._FocusDragTick then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._FocusDragTick)
      self._FocusDragTick = nil
    end
    self._FocusDragElapsed = nil
    self._FocusDragDelay = nil
    self._FocusDragOpenPhase = nil
    self._FocusDragInterp = nil
  end
  
  function Cls:FocusDragOnNotebookOpen()
    self:CancelFocusDragTick()
    if not (self.WidgetBP and self.WidgetBP.DragPanel_Node) or not self.CurrentHuntObject then
      return
    end
    local snap, P = self.LastSnapshot, self:GetFlowChartDataSystem():GetHuntNotebookPageState()
    if snap and snap.pageState ~= P.Claimed then
      return
    end
    self._FocusDragOpenPhase = "waitBoss"
    self._FocusDragElapsed = 0
    self._FocusDragTick = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnFocusDragTick)
  end
  
  function Cls:FocusDragNext(bInterp, delaySec)
    self:CancelFocusDragTick()
    if not (self.WidgetBP and self.WidgetBP.DragPanel_Node) or not self.CurrentHuntObject then
      return
    end
    local snap, P = self.LastSnapshot, self:GetFlowChartDataSystem():GetHuntNotebookPageState()
    if snap and snap.pageState ~= P.Claimed then
      return
    end
    self._FocusDragInterp = false ~= bInterp
    self._FocusDragDelay = delaySec or 0
    self._FocusDragElapsed = 0
    self._FocusDragTick = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnFocusDragTick)
  end
  
  local OPEN_FOCUS_BOSS_DELAY_SEC = 0.3
  local OPEN_FOCUS_CURRENT_DELAY_SEC = 1.0
  
  function Cls:OnFocusDragTick_OpenSequence(dt)
    self._FocusDragElapsed = (self._FocusDragElapsed or 0) + (dt or 0)
    if self._FocusDragOpenPhase == "waitBoss" then
      if self._FocusDragElapsed < OPEN_FOCUS_BOSS_DELAY_SEC then
        return
      end
      self:FocusDragAtBoss(false)
      if self:IsNotebookAtBossDisplayStage() then
        self:CancelFocusDragTick()
        return
      end
      self._FocusDragOpenPhase = "waitCurrent"
      self._FocusDragElapsed = 0
      return
    end
    if self._FocusDragOpenPhase == "waitCurrent" then
      if self._FocusDragElapsed < OPEN_FOCUS_CURRENT_DELAY_SEC then
        return
      end
      self:FocusDragAtDataStage(self:GetCurrentStage(), true)
      self:CancelFocusDragTick()
    end
  end
  
  function Cls:OnFocusDragTick(dt)
    if self._FocusDragOpenPhase then
      self:OnFocusDragTick_OpenSequence(dt)
      return
    end
    self._FocusDragElapsed = (self._FocusDragElapsed or 0) + (dt or 0)
    if self._FocusDragElapsed < (self._FocusDragDelay or 0) then
      return
    end
    local bInterp = self._FocusDragInterp ~= false
    self:FocusDrag(bInterp)
    self:CancelFocusDragTick()
  end
  
  local WHEEL_SCROLL_STEP = 200
  
  function Cls:OnDragPanelWheel(_, _KeyName, WheelValue, _MousePosition)
    if not self.WidgetBP or not self.WidgetBP.DragPanel_Node then
      return
    end
    if not self.CurrentHuntObject then
      return
    end
    local drag = self.WidgetBP.DragPanel_Node
    local curOffset = drag:GetCurrentOffset()
    local newOffsetY = curOffset.Y + WheelValue * WHEEL_SCROLL_STEP
    drag:SetTargetOffset(UE.FVector2D(0, newOffsetY), false)
  end
  
  function Cls:CancelNotebookAsyncIconLoads()
    if self._BossAvatarIconLoadHandle then
      _SP.LoadManager:ReleaseLoadHandle(self._BossAvatarIconLoadHandle)
      self._BossAvatarIconLoadHandle = nil
    end
    if self._EventIconLoadHandleByKey then
      for Key, Handle in pairs(self._EventIconLoadHandleByKey) do
        _SP.LoadManager:ReleaseLoadHandle(Handle)
        self._EventIconLoadHandleByKey[Key] = nil
      end
    end
  end
end

return M
