local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")
local lc_NodeState_DeduceBtn = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")

function lc_NodeState_DeduceBtn:OnDeduceBtnPresentationFromLayout(WidgetBP, board, DeduceBtnID)
  self:ApplyDeduceBtnPresentation(board, DeduceBtnID)
end

function lc_NodeState_DeduceBtn:ApplyDeduceBtnPresentation(board, DeduceBtnID)
  self._BoardForDeduceBtn = board
  self._DeduceBtnId = DeduceBtnID
  local wbp = self.WidgetBP
  if not wbp then
    return
  end
  wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if wbp.CanvasPanel_Widget and wbp.CanvasPanel_Widget.SetRenderOpacity then
    wbp.CanvasPanel_Widget:SetRenderOpacity(1)
  end
  if wbp.Common_In then
    wbp:PlayAnimation(wbp.Common_In)
  end
  board.DeduceBtnMap[DeduceBtnID] = wbp
  _SP.Logger.LogFormat("[CBN_Deduce] ApplyDeduceBtnPresentation \229\183\178\230\179\168\229\134\140 DeduceBtnID=%d into DeduceBtnMap, \230\167\189NodeName=%s WidgetType=%s", DeduceBtnID, tostring(self.NodeName or "?"), tostring(self.WidgetType or "?"))
  if board and board.NotifyDeduceBtnRegistered then
    board:NotifyDeduceBtnRegistered()
  end
  if not self._DeduceBtnEventBinds then
    self._DeduceBtnEventBinds = {}
    self._DeduceBtnEventBinds.OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(wbp.Btn_Click.OnClicked, self, self.OnDeduceBtnClicked, DeduceBtnID)
    self._DeduceBtnEventBinds.Hovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(wbp.Btn_Click.OnHovered, self, self.OnDeduceBtnHovered, wbp, DeduceBtnID)
    self._DeduceBtnEventBinds.UnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(wbp.Btn_Click.OnUnhovered, self, self.OnDeduceBtnUnHovered, wbp, DeduceBtnID)
    self._DeduceBtnEventBinds.Pressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(wbp.Btn_Click.OnPressed, self, self.OnDeduceBtnPressed, wbp, DeduceBtnID)
    self._DeduceBtnEventBinds.Released = _SP.DelegateEntry:RegisterMulticastCPPDelegate(wbp.Btn_Click.OnReleased, self, self.OnDeduceBtnReleased, wbp)
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] InitDeduceBtn - \229\136\157\229\167\139\229\140\150\230\142\168\230\188\148\230\140\137\233\146\174: %d", DeduceBtnID)
end

function lc_NodeState_DeduceBtn:OnDeduceBtnClicked(DelegateID, DeduceBtnID)
  local board = self._BoardForDeduceBtn
  if not board then
    return
  end
  if board.bInUIAnimState then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnDeduceBtnClicked - \230\142\168\230\188\148\230\140\137\233\146\174\232\162\171\231\130\185\229\135\187: %d", DeduceBtnID)
  board:OnDeduceBtnClicked(DeduceBtnID)
end

function lc_NodeState_DeduceBtn:OnDeduceBtnHovered(DelegateID, DeduceBtnWidget, DeduceBtnID)
  if DeduceBtnWidget.Hover then
    DeduceBtnWidget:PlayAnimation(DeduceBtnWidget.Hover)
  end
end

function lc_NodeState_DeduceBtn:OnDeduceBtnUnHovered(DelegateID, DeduceBtnWidget, DeduceBtnID)
  if DeduceBtnWidget.Hover then
    DeduceBtnWidget:PlayAnimation(DeduceBtnWidget.Hover, 0, 1, 1)
  end
end

function lc_NodeState_DeduceBtn:OnDeduceBtnPressed(DelegateID, DeduceBtnWidget, DeduceBtnID)
  if DeduceBtnWidget.Click then
    DeduceBtnWidget:PlayAnimation(DeduceBtnWidget.Click)
  end
end

function lc_NodeState_DeduceBtn:OnDeduceBtnReleased(DelegateID, DeduceBtnWidget)
  if DeduceBtnWidget.Click then
    DeduceBtnWidget:PlayAnimationReverse(DeduceBtnWidget.Click)
  end
end

function lc_NodeState_DeduceBtn:UnbindDeduceBtnCppDelegates()
  if self._DeduceBtnEventBinds then
    for _, BindID in pairs(self._DeduceBtnEventBinds) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
      end
    end
    self._DeduceBtnEventBinds = nil
  end
end

function lc_NodeState_DeduceBtn:UnbindBoardNodePresentationBinds()
  self:UnbindDeduceBtnCppDelegates()
  self._BoardForDeduceBtn = nil
  self._DeduceBtnId = nil
  Base.UnbindBoardNodePresentationBinds(self)
end

return lc_NodeState_DeduceBtn
