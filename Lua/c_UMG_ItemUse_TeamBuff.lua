local c_UMG_ItemUse_TeamBuff = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_ItemUse_Base")
local Visible = UE.ESlateVisibility.SelfHitTestInvisible
local Collapsed = UE.ESlateVisibility.Collapsed

function c_UMG_ItemUse_TeamBuff:OnInitialize()
  c_UMG_ItemUse_TeamBuff.Super.OnInitialize(self)
  self.BuffUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BuffUITable)
end

function c_UMG_ItemUse_TeamBuff:ResetRuntimeState()
  c_UMG_ItemUse_TeamBuff.Super.ResetRuntimeState(self)
  self.BuffIconPaths = {}
  self.UnchangedBuffDisplayInfoList = {}
end

function c_UMG_ItemUse_TeamBuff:OnRefreshContent()
  c_UMG_ItemUse_TeamBuff.Super.OnRefreshContent(self)
  self:RebuildBuffList()
end

function c_UMG_ItemUse_TeamBuff:OnConfirm()
  local DataSystem = self.DataSystem
  DataSystem:RefreshTeamBuffPreview()
  if DataSystem:IsTeamBuffReplacePreview() then
    DataSystem:OpenLimitConfirmDialog({
      ContentID = 1010900172,
      ContentParam = DataSystem:GetReplaceBuffDescText(),
      LuaObject = self,
      ConfirmCallBack = self.UseItem,
      CancelCallBack = self.OnClickCancel
    })
    return
  end
  self:UseItem()
end

function c_UMG_ItemUse_TeamBuff:RebuildBuffList()
  if self.DataSystem:IsDuringUseItemFlow() then
    return
  end
  local BuffWidget = self.WidgetBP.UMG_BagConsume_BuffItem
  if not BuffWidget then
    return
  end
  local DataSystem = self.DataSystem
  local Preview = DataSystem:GetTeamBuffPreview()
  local CurrentList = Preview and Preview.CurrentTeamBuffDisplayInfoList or {}
  local ReplaceBuffIndex = DataSystem:IsTeamBuffReplacePreview() and Preview.ReplaceBuffIndex
  self.UnchangedBuffDisplayInfoList = {}
  for Index, DisplayInfo in ipairs(CurrentList) do
    if Index ~= ReplaceBuffIndex then
      table.insert(self.UnchangedBuffDisplayInfoList, DisplayInfo)
    end
  end
  BuffWidget.UniFallView_Buff:BP_SetListItems(#self.UnchangedBuffDisplayInfoList)
  local ReplacedBuff = ReplaceBuffIndex and CurrentList[ReplaceBuffIndex]
  self:ShowBuffEntry(BuffWidget.Buff_Item01, ReplacedBuff)
  self:ShowBuffEntry(BuffWidget.Buff_Item02, Preview and Preview.NewBuffDisplayInfo, true)
  BuffWidget.Image_Arrow:SetVisibility(ReplacedBuff and Visible or Collapsed)
end

function c_UMG_ItemUse_TeamBuff:ShowBuffEntry(Widget, DisplayInfo, IsNewBuff)
  if not Widget then
    return
  end
  local BuffInfo = DisplayInfo and self.BuffUITable and self.BuffUITable[DisplayInfo.BuffEffectID]
  local IconPath = BuffInfo and BuffInfo.IconPath
  self.BuffIconPaths[Widget] = IconPath
  Widget:SetVisibility(IconPath and "" ~= IconPath and Visible or Collapsed)
  local LightVisibility = IsNewBuff and DisplayInfo and Visible or Collapsed
  Widget.Image_Light01_Fx_Glow:SetVisibility(LightVisibility)
  Widget.Image_Light02:SetVisibility(LightVisibility)
  Widget.Text_level:SetText(DisplayInfo and DisplayInfo.BuffGrade and DisplayInfo.BuffGrade > 0 and tostring(DisplayInfo.BuffGrade) or "")
  if IconPath and "" ~= IconPath then
    self:LoadIcon(IconPath, self, self.OnBuffIconLoaded, Widget, IconPath)
  end
end

function c_UMG_ItemUse_TeamBuff:BindEvent_UMG_BagConsume_BuffItem_UniFallView_Buff_BP_OnEntryInitialized(EngineIndex, Widget)
  if not Widget then
    return
  end
  self:ShowBuffEntry(Widget, self.UnchangedBuffDisplayInfoList[EngineIndex + 1])
end

function c_UMG_ItemUse_TeamBuff:BindEvent_UMG_BagConsume_BuffItem_Button_Buff_OnClicked()
  local Preview = self.DataSystem:GetTeamBuffPreview()
  if not Preview then
    return
  end
  self.DataSystem.BuffDetailsPreview = Preview
  self.ViewModel:OpenWidget("UMG_Bag_BuffDetails")
end

function c_UMG_ItemUse_TeamBuff:OnBuffIconLoaded(Texture, Widget, IconPath)
  if Texture and Widget and self.BuffIconPaths[Widget] == IconPath then
    Widget.Image_Icon:SetBrushFromTexture(Texture)
  end
end

return c_UMG_ItemUse_TeamBuff
