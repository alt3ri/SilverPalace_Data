local c_UMG_Bag_BuffDetails = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local Visible = UE.ESlateVisibility.SelfHitTestInvisible
local Collapsed = UE.ESlateVisibility.Collapsed
local NewBuffTag = 6
local ReplaceBuffTag = 7

function c_UMG_Bag_BuffDetails:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DataSystem = self:GetSubModuleSystem("Data")
  self.BuffUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BuffUITable)
  self.OutsideBuffModule = self.ParentSubModule:GetOutsideBuffModule()
  self.DisplayEntries = {}
  self.EntryIconPaths = {}
end

function c_UMG_Bag_BuffDetails:OnShow()
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_Text_Close_Text", 1910000034)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1000002009)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text", 1000001020)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text", 1000002004)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text", 1000001002)
  self:RefreshPreview(self.DataSystem and self.DataSystem.BuffDetailsPreview)
end

function c_UMG_Bag_BuffDetails:BindEvent_UniFallView_Buff_BP_OnListInitFinished()
  local bCanScroll = self.WidgetBP.UniFallView_Buff:IsScrollable()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.ClosePrompt, bCanScroll and 1 or 2, false)
end

function c_UMG_Bag_BuffDetails:OnHidden()
  self.DisplayEntries = {}
  self.EntryIconPaths = {}
  if self.DataSystem then
    self.DataSystem.BuffDetailsPreview = nil
  end
end

function c_UMG_Bag_BuffDetails:RefreshPreview(Preview)
  self.DisplayEntries = {}
  if Preview then
    if Preview.NewBuffDisplayInfo then
      self.DisplayEntries[#self.DisplayEntries + 1] = {
        DisplayInfo = Preview.NewBuffDisplayInfo,
        Tag = NewBuffTag
      }
    end
    local CurrentList = Preview.CurrentTeamBuffDisplayInfoList or {}
    local ReplaceIndex = Preview.ReplaceBuffIndex
    if ReplaceIndex and CurrentList[ReplaceIndex] then
      self.DisplayEntries[#self.DisplayEntries + 1] = {
        DisplayInfo = CurrentList[ReplaceIndex],
        Tag = ReplaceBuffTag
      }
    end
    for Index, DisplayInfo in ipairs(CurrentList) do
      if Index ~= ReplaceIndex then
        self.DisplayEntries[#self.DisplayEntries + 1] = {DisplayInfo = DisplayInfo}
      end
    end
  end
  self.WidgetBP.UniFallView_Buff:BP_SetListItems(#self.DisplayEntries)
end

function c_UMG_Bag_BuffDetails:GetBuffDescription(DisplayInfo)
  local BuffID = DisplayInfo and DisplayInfo.OutsideBuffData and DisplayInfo.OutsideBuffData.ID
  if not BuffID or not self.OutsideBuffModule then
    return ""
  end
  return self.OutsideBuffModule:GetBuffDescText(BuffID) or ""
end

function c_UMG_Bag_BuffDetails:BindEvent_UniFallView_Buff_BP_OnEntryInitialized(EngineIndex, Widget)
  local Entry = self.DisplayEntries[EngineIndex + 1]
  if not Widget or not Entry then
    return
  end
  local DisplayInfo = Entry.DisplayInfo
  local BuffItem = Widget.UMG_Bag_Buff_Item
  local BuffConfig = self.BuffUITable and self.BuffUITable[DisplayInfo.BuffEffectID]
  local IconPath = BuffConfig and BuffConfig.IconPath
  self.EntryIconPaths[Widget] = IconPath
  BuffItem.Text_level:SetText(DisplayInfo.BuffGrade and DisplayInfo.BuffGrade > 0 and tostring(DisplayInfo.BuffGrade) or "")
  BuffItem.Image_Icon:SetVisibility(IconPath and "" ~= IconPath and Visible or Collapsed)
  local IsNewBuff = Entry.Tag == NewBuffTag
  local LightVisibility = IsNewBuff and Visible or Collapsed
  BuffItem.Image_Light01_Fx_Glow:SetVisibility(LightVisibility)
  BuffItem.Image_Light02:SetVisibility(LightVisibility)
  if IconPath and "" ~= IconPath then
    self:LoadIcon(IconPath, self, self.OnBuffIconLoaded, Widget, IconPath)
  end
  Widget.Text_Desc:SetText(self:GetBuffDescription(DisplayInfo))
  Widget.Image_Bg:SetVisibility(0 == EngineIndex % 2 and Visible or Collapsed)
  local CornerTag = Widget.UMG_CornerTag_Common
  if Entry.Tag then
    CornerTag:WBPSetState(Entry.Tag)
    local TagTextID = Entry.Tag == NewBuffTag and 1010900170 or 1010900171
    local TagText = _SP.MultiLanguageManager:GetLanguageTransData(TagTextID)
    CornerTag.Text_CornerTag:SetText(TagText)
    CornerTag:SetVisibility(Visible)
  else
    CornerTag:SetVisibility(Collapsed)
  end
end

function c_UMG_Bag_BuffDetails:OnBuffIconLoaded(Texture, Widget, IconPath)
  if Texture and Widget and self.EntryIconPaths[Widget] == IconPath then
    Widget.UMG_Bag_Buff_Item.Image_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Bag_BuffDetails:BindEvent_Button_Buff_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_Bag_BuffDetails
