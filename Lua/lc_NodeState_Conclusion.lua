local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local BoardUMGTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
local lc_NodeState_Conclusion = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")

function lc_NodeState_Conclusion:OnConclusionPresentationFromLayout(WidgetBP, board, ConclusionID, logicalNodeId)
  self:ApplyConclusionBoardPresentation(board, ConclusionID, logicalNodeId)
end

function lc_NodeState_Conclusion:ApplyConclusionBoardPresentation(board, ConclusionID, logicalNodeId)
  self._BoardForBoardInteraction = board
  local WidgetBP = self.WidgetBP
  if not WidgetBP then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowConclusionNode - \230\156\170\230\137\190\229\136\176WidgetBP, ConclusionID: %d", ConclusionID)
    return
  end
  self:UnbindBoardCppClickIfAny()
  self._BoardCppClickBindId = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnClicked, self, self.OnBoardConclusionClicked, ConclusionID)
  self:UnbindBoardGamepadBindsIfAny()
  local ConclusionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable, ConclusionID)
  if ConclusionCfg and WidgetBP.Text_Conclusion then
    WidgetBP.Text_Conclusion:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ConclusionCfg.CardNameID))
  end
  local styleRow = board:GetCaseWidgetStyleRow()
  if styleRow then
    lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
      styleRow = styleRow,
      boardUmgType = BoardUMGTypeEnum.Conclusion,
      widgetBP = WidgetBP,
      iconLoader = board.IconLoader,
      owner = board
    })
  end
  local bSkipReplay = self._BoardPresentationLastConclusionID == ConclusionID and WidgetBP.Common_In and WidgetBP:GetVisibility() ~= UE.ESlateVisibility.Collapsed
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if WidgetBP.Common_In and not bSkipReplay then
    self._BoardPresentationLastConclusionID = ConclusionID
    _SP.Logger.LogFormat("[CBN_COMMONIN] ApplyConclusionBoardPresentation ConclusionID=%s play Common_In", tostring(ConclusionID))
    WidgetBP:PlayAnimation(WidgetBP.Common_In)
  elseif WidgetBP.Common_In then
    _SP.Logger.LogFormat("[CBN_COMMONIN] ApplyConclusionBoardPresentation ConclusionID=%s \229\183\178\229\177\149\231\164\186\232\183\179\232\191\135\233\135\141\230\146\173", tostring(ConclusionID))
  end
end

function lc_NodeState_Conclusion:OnBoardConclusionClicked(DelegateID, ConclusionID)
  local board = self._BoardForBoardInteraction
  if not board then
    return
  end
  if board.bInUIAnimState then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] ConclusionOnClick - ConclusionID: %d", ConclusionID)
  board.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(ConclusionID, board.ParentSubModule.SubModuleConfig.DetailsType.Conclusion)
end

function lc_NodeState_Conclusion:UnbindBoardNodePresentationBinds()
  Base.UnbindBoardNodePresentationBinds(self)
  self._BoardForBoardInteraction = nil
end

function lc_NodeState_Conclusion:OnHidden(WidgetIndex)
  local bp = self.WidgetBP
  if bp and WidgetIndex == self.WidgetIndex then
    local mapRows = lt_CSM_CBN_CaseWidgetTable.GetMappingRowsForBoardUmgType(BoardUMGTypeEnum.Conclusion)
    for _, mrow in ipairs(mapRows) do
      if mrow.CaseWidgetTableName == "ConclusionSelectionImagePath" then
        local comp = mrow.CaseWidgetUMGComponentName
        if comp then
          local img = bp[comp]
          if img and img.SetOpacity then
            img:SetOpacity(0)
          end
        end
        break
      end
    end
  end
  Base.OnHidden(self, WidgetIndex)
end

return lc_NodeState_Conclusion
