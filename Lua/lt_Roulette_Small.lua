local lt_Roulette_Small = {}
local RootWidgetPrefix = "Roulette_Small_"
local RouletteBoxWidgetNameMap = {
  Up = {
    Icon = "Item_Up",
    InputPrompt = "InputPrompt_Up"
  },
  Down = {
    Icon = "Item_Down",
    InputPrompt = "InputPrompt_Down"
  },
  Left = {
    Icon = "Item_Left",
    InputPrompt = "InputPrompt_Left"
  },
  Right = {
    Icon = "Item_Right",
    InputPrompt = "InputPrompt_Right"
  }
}
local RouletteBoxDirections = {
  "Up",
  "Right",
  "Down",
  "Left"
}
local NullIconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Roulette/img_Roulette_Null1.img_Roulette_Null1"
local SMC_Common_Roulette = require("Module/CommonSubModule/SubModule_Roulette/SMC_Common_Roulette")
local NormalColorValue = SMC_Common_Roulette.ViewModelVariableTable.PrevIewColor_6.Value
local BoxNormalColor = UE.FLinearColor(NormalColorValue.R, NormalColorValue.G, NormalColorValue.B, NormalColorValue.A)
local GamepadKeyImages = {
  Left = {
    Up = 1000001027,
    Down = 1000001028,
    Left = 1000001030,
    Right = 1000001029,
    Tips = 1000001025
  },
  Right = {
    Up = 1000001004,
    Down = 1000001001,
    Left = 1000001003,
    Right = 1000001002,
    Tips = 1000001026
  }
}

function lt_Roulette_Small:OnConstruct(HostWidgetBP, WheelType)
  self.HostWidgetBP = HostWidgetBP
  self.WheelType = WheelType
  self.IsShow = false
  self.bPresented = false
  self.bPlayingOut = false
  self.NowIndex = 0
  self.TextureHandleMap = {}
  local RootWidgetName = RootWidgetPrefix .. WheelType
  self.RootWidget = HostWidgetBP and HostWidgetBP[RootWidgetName] or nil
  if self.RootWidget then
    self.RootWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    _SP.Logger.LogWarn("lt_Roulette_Small:OnConstruct root widget missing, RootWidget=%s", tostring(RootWidgetName))
  end
  local ChangeTipsText = _SP.MultiLanguageManager:GetLanguageTransData(1000012227)
  self.RootWidget.Text_Tips:SetText(ChangeTipsText)
  self:InitBoxPromopt()
end

function lt_Roulette_Small:OnDestruct()
  for _, Handle in pairs(self.TextureHandleMap) do
    _SP.LoadManager:ReleaseLoadHandle(Handle)
  end
  self.TextureHandleMap = {}
  self.RootWidget = nil
  self.HostWidgetBP = nil
end

function lt_Roulette_Small:RefreshRouletteBoxs(ItemArray, bCanSwitchPage, bPresentNow)
  if type(ItemArray) ~= "table" or next(ItemArray) == nil or not self.RootWidget then
    self:HideRoulette()
    return
  end
  self.NowIndex = 0
  for Index, Direction in ipairs(RouletteBoxDirections) do
    local Item = ItemArray[Index]
    local IconPath = NullIconPath
    if type(Item) == "table" and Item.bPlaceholder ~= true and true ~= Item.bEmpty and nil ~= Item.SystemJumpID then
      local bIsUnlock = _SP.SystemFunctionController:IsSystemJumpUnlock(Item.SystemJumpID)
      if bIsUnlock and type(Item.IconPath) == "string" and Item.IconPath ~= "" then
        IconPath = Item.IconPath
      end
    end
    local Icon, InputPrompt = self:GetBoxWidgets(Direction)
    if nil == Icon or nil == InputPrompt then
      _SP.Logger.LogWarn("lt_Roulette_Small:RefreshRouletteBoxs widget missing, WheelType=%s, Direction=%s", tostring(self.WheelType), tostring(Direction))
    elseif nil ~= Item then
      InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Icon.EmptyState:SetVisibility(UE.ESlateVisibility.Collapsed)
      Icon.Icon:SetColorAndOpacity(BoxNormalColor)
      self:LoadBoxIcon(Direction, Icon.Icon, IconPath)
    else
      InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
      Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if self.RootWidget.Overlay_Tips then
    self.RootWidget.Overlay_Tips:SetVisibility(true == bCanSwitchPage and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  self.IsShow = true
  if true == bPresentNow then
    self:PlayIn()
  end
end

function lt_Roulette_Small:PlayIn()
  if not self.IsShow or self.RootWidget == nil then
    return
  end
  local bReplay = self.bPresented ~= true or true == self.bPlayingOut
  self.bPresented = true
  self.bPlayingOut = false
  self.RootWidget:StopAnimation(self.RootWidget.Common_Out)
  self.RootWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if bReplay then
    _SP.Logger.LogFormat("[QuickWheel] small %s play in", tostring(self.WheelType))
    self.RootWidget:PlayAnimation(self.RootWidget.Common_In, 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
end

function lt_Roulette_Small:HideRoulette()
  if not self.IsShow then
    return
  end
  for _, Direction in ipairs(RouletteBoxDirections) do
    self:ReleaseBoxIcon(Direction)
  end
  local bPresented = self.bPresented
  self.IsShow = false
  self.bPresented = false
  self.bPlayingOut = false
  self.NowIndex = 0
  if bPresented and self.RootWidget then
    self.RootWidget:PlayAnimation(self.RootWidget.Common_Out, 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
end

function lt_Roulette_Small:PlayOut()
  if not self.IsShow or self.bPresented ~= true or self.RootWidget == nil then
    return
  end
  self.bPlayingOut = true
  _SP.Logger.LogFormat("[QuickWheel] small %s play out", tostring(self.WheelType))
  self.RootWidget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  self.RootWidget:StopAnimation(self.RootWidget.Common_In)
  self.RootWidget:PlayAnimation(self.RootWidget.Common_Out, 0, 1, UE.EUMGSequencePlayMode.Forward)
end

function lt_Roulette_Small:CollapseRoulette()
  if self.RootWidget == nil then
    return
  end
  self.RootWidget:StopAnimation(self.RootWidget.Common_Out)
  self.RootWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.bPresented = false
  self.bPlayingOut = false
  _SP.Logger.LogFormat("[QuickWheel] small %s collapse", tostring(self.WheelType))
end

function lt_Roulette_Small:GetBoxWidgets(Direction)
  local Names = RouletteBoxWidgetNameMap[Direction]
  if self.RootWidget == nil or nil == Names then
    return nil
  end
  return self.RootWidget[Names.Icon], self.RootWidget[Names.InputPrompt]
end

function lt_Roulette_Small:InitBoxPromopt()
  local KeyImageMap = GamepadKeyImages[self.WheelType]
  if nil == KeyImageMap then
    _SP.Logger.LogWarn("lt_Roulette_Small:InitBoxPromopt no GamepadKeyImages, WheelType=%s", tostring(self.WheelType))
    return
  end
  for _, Direction in ipairs(RouletteBoxDirections) do
    local TextID = KeyImageMap[Direction]
    local _, InputPrompt = self:GetBoxWidgets(Direction)
    if nil == InputPrompt or nil == TextID then
      _SP.Logger.LogWarn("lt_Roulette_Small:InitBoxPromopt InputPrompt missing, WheelType=%s, Direction=%s", tostring(self.WheelType), tostring(Direction))
    else
      InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      InputPrompt:WBPSetText(self:GetLocalizedRichText(TextID))
    end
  end
  local TipsWidget = self.RootWidget and self.RootWidget.InputPrompt_Tips or nil
  if nil == TipsWidget then
    _SP.Logger.LogWarn("lt_Roulette_Small:InitBoxPromopt InputPrompt_Tips missing, WheelType=%s", tostring(self.WheelType))
  else
    TipsWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    TipsWidget:WBPSetText(self:GetLocalizedRichText(KeyImageMap.Tips))
  end
end

function lt_Roulette_Small:LoadBoxIcon(Direction, IconWidget, IconPath)
  self:ReleaseBoxIcon(Direction)
  local Handle = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnLoadBoxIcon, {IconWidget, Direction}, "Roulette")
  if Handle and Handle > 0 then
    self.TextureHandleMap[Direction] = Handle
  end
end

function lt_Roulette_Small:ReleaseBoxIcon(Direction)
  local Handle = self.TextureHandleMap[Direction]
  if Handle then
    _SP.LoadManager:ReleaseLoadHandle(Handle)
    self.TextureHandleMap[Direction] = nil
  end
end

function lt_Roulette_Small:OnLoadBoxIcon(DelegateID, Texture, IconWidget, Direction, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("lt_Roulette_Small:OnLoadBoxIcon load failed, WheelType=%s, Direction=%s, ErrorCode=%s", tostring(self.WheelType), tostring(Direction), tostring(ErrorCode))
    return
  end
  if nil == Texture or nil == IconWidget then
    _SP.Logger.LogError("lt_Roulette_Small:OnLoadBoxIcon Texture or IconWidget is nil, WheelType=%s, Direction=%s", tostring(self.WheelType), tostring(Direction))
    return
  end
  IconWidget:SetBrushFromTexture(Texture)
end

function lt_Roulette_Small:GetLocalizedRichText(TextID)
  return _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
end

function lt_Roulette_Small:SetSelectedIndex(Index)
  if type(Index) ~= "number" or Index < 0 or Index > #RouletteBoxDirections then
    _SP.Logger.LogWarn("lt_Roulette_Small:SetSelectedIndex invalid Index=%s, WheelType=%s", tostring(Index), tostring(self.WheelType))
    Index = 0
  end
  if Index == self.NowIndex then
    return
  end
  self:SetBoxPressed(RouletteBoxDirections[self.NowIndex], false)
  self.NowIndex = Index
  self:SetBoxPressed(RouletteBoxDirections[Index], true)
end

function lt_Roulette_Small:SetBoxPressed(Direction, bPressed)
  local Names = nil ~= Direction and RouletteBoxWidgetNameMap[Direction] or nil
  local BoxWidget = self.RootWidget and Names and self.RootWidget[Names.Icon] or nil
  if nil == BoxWidget then
    return
  end
  local PressAnim = BoxWidget.Press
  if nil == PressAnim then
    return
  end
  BoxWidget:StopAnimation(PressAnim)
  BoxWidget:PlayAnimation(PressAnim, 0, 1, bPressed and UE.EUMGSequencePlayMode.Forward or UE.EUMGSequencePlayMode.Reverse)
end

return lt_Roulette_Small
