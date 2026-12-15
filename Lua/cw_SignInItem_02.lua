local cw_SignInItem_Base = require("Module/MainModule_BigWorld/SM_BW_SignInActivityUI/ChildWidget/cw_SignInItem_Base")
local cw_SignInItem_02 = _SP.LuaClass(cw_SignInItem_Base)
cw_SignInItem_02.WidgetNameMap = {
  DayText = "SPTextBlock_Num",
  StateText = "Text_State",
  ClaimedMask = "Img_Mask",
  ClaimButton = "Btn_Click",
  RewardItems = {"Item_1", "Item_2"},
  RewardItemClickArea = "Btn_ClickArea"
}

function cw_SignInItem_02:InitStaticUI()
  local Widget = self.Widget
  Widget.Input_Prompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  _SP.UIManager:SetNavigationContextId(Widget.Item_1, 1, false)
  _SP.UIManager:SetNavigationContextId(Widget.Item_2, 1, false)
end

function cw_SignInItem_02:UpdateStyleUI()
  local Widget = self.Widget
  local RewardInfo = self.RewardInfo
  if self.bJackpot then
    Widget.Switch_Rewards:SetActiveWidgetIndex(0)
  else
    Widget.Switch_Rewards:SetActiveWidgetIndex(1)
  end
  local CanClaim = RewardInfo.CanClaim
  local GetVis = CanClaim and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.BigRewards_Get:SetVisibility(GetVis)
  Widget.SmallRewards_Get:SetVisibility(GetVis)
  local CornerVis = RewardInfo.TomorrowAvailable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.UMG_Corner:SetVisibility(CornerVis)
  Widget.UMG_Corner.Text_TagName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RewardInfo.TomorrowAvailableText))
  local RewardItems = RewardInfo.RewardItems or {}
  if RewardItems[1] then
    self:RegisterRewardRedDot(Widget.Item_1.RedDot)
  end
  if RewardItems[2] then
    self:RegisterRewardRedDot(Widget.Item_2.RedDot)
  end
  if CanClaim then
    _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  else
    _SP.UIManager:SetNavigationContextId(Widget, 0, false)
  end
  Widget.Input_Prompt:SetVisibility(UE.ESlateVisibility.Collapsed)
end

return cw_SignInItem_02
