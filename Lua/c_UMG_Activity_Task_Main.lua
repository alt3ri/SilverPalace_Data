local c_UMG_Activity_Task_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ActivityTaskController = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityTaskUI/ChildWidget/cw_Activity_Task")
local ActivityTaskStyleBasePath = "/Game/UI/Common/Atlas/Icon/Activity/ActivityTask/"

local function IsValidActivityTaskStyleFolderName(FolderName)
  return type(FolderName) == "string" and "" ~= FolderName and "." ~= FolderName and ".." ~= FolderName and not FolderName:find("/", 1, true) and not FolderName:find("\\", 1, true)
end

function c_UMG_Activity_Task_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    NameBoard_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_HorizontalBox_Char_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameBoard_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ActivityTaskStyleDefaultBrushes = {}
  self.ActivityTaskStyleActivityID = nil
  self.ActivityTaskStyleLoadGeneration = 0
  self.bActivityTaskStyleAlive = true
  self.TaskChildCtrls = {}
  self.DataSystem = self:GetSubModuleSystem("ActivityTaskUIDataSystem")
  self:CacheActivityTaskStyleDefaultBrushes()
  self.PopupModule = self:GetOtherSubModule("Popup")
  if self.PopupModule then
    self.PopupSystem = self.PopupModule:GetSubModuleSystem("PopupSystem")
  end
  self.TaskListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Task.BP_OnEntryInitialized, self, self.OnTaskInitialized)
  self.TaskListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Task.BP_OnEntryReleased, self, self.OnTaskReleased)
  self.ActivityTaskSystem = self:GetOtherSubModule("ActivityTask")
  if self.ActivityTaskSystem then
    self.Handle_UpdataActivity = self.ActivityTaskSystem:RegisterActivityTaskRewardDelegate(self, self.UpdataActivityDate)
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function c_UMG_Activity_Task_Main:OnUnInitialize()
  self.bActivityTaskStyleAlive = false
  self.ActivityTaskStyleLoadGeneration = (self.ActivityTaskStyleLoadGeneration or 0) + 1
  if self.TaskListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskListInitHandle)
    self.TaskListInitHandle = nil
  end
  if self.TaskListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskListReleaseHandle)
    self.TaskListReleaseHandle = nil
  end
  if self.Handle_UpdataActivity then
    self.ActivityTaskSystem:UnRegisterActivityTaskRewardDelegate(self.Handle_UpdataActivity)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for i, ChildCtrl in pairs(self.TaskChildCtrls) do
    ChildCtrl:UnLoadWidget()
  end
  self.TaskChildCtrls = {}
end

function c_UMG_Activity_Task_Main:CacheActivityTaskStyleDefaultBrushes()
  local SubModuleConfig = self.DataSystem and self.DataSystem.SubModuleConfig
  local ActivityTaskStyleMappings = SubModuleConfig and SubModuleConfig.ActivityTaskStyleMappings or {}
  for _, Mapping in ipairs(ActivityTaskStyleMappings) do
    for _, WidgetName in ipairs(Mapping.WidgetNames) do
      local ImageWidget = self.WidgetBP and self.WidgetBP[WidgetName]
      if ImageWidget then
        self.ActivityTaskStyleDefaultBrushes[WidgetName] = ImageWidget.Brush
      end
    end
  end
end

function c_UMG_Activity_Task_Main:RestoreActivityTaskStyleDefaultBrushes()
  for WidgetName, DefaultBrush in pairs(self.ActivityTaskStyleDefaultBrushes or {}) do
    local ImageWidget = self.WidgetBP and self.WidgetBP[WidgetName]
    if ImageWidget and DefaultBrush then
      ImageWidget:SetBrush(DefaultBrush)
    end
  end
end

function c_UMG_Activity_Task_Main:UpdateActivityTaskStyle()
  if not self.bActivityTaskStyleAlive or not self.DataSystem then
    return
  end
  local ActivityID = self.DataSystem:GetActivityID()
  if nil == ActivityID then
    ActivityID = 0
  end
  if self.ActivityTaskStyleActivityID == ActivityID then
    return
  end
  self.ActivityTaskStyleActivityID = ActivityID
  self.ActivityTaskStyleLoadGeneration = self.ActivityTaskStyleLoadGeneration + 1
  local LoadGeneration = self.ActivityTaskStyleLoadGeneration
  self:RestoreActivityTaskStyleDefaultBrushes()
  if type(ActivityID) ~= "number" or ActivityID <= 0 or not self.IconLoader then
    return
  end
  local DataManager = _SP.DataManager
  local TableType = DataManager and DataManager.DBConfig and DataManager.DBConfig.TableType
  local StyleTableType = TableType and TableType.C_ActivityTaskStyleConfig
  if not StyleTableType then
    _SP.Logger.LogWarn("ActivityTask style table type is unavailable")
    return
  end
  local StyleConfig = DataManager:GetTableRowByID(StyleTableType, ActivityID)
  if not StyleConfig then
    return
  end
  local FolderName = StyleConfig.StyleFolderName
  if not IsValidActivityTaskStyleFolderName(FolderName) then
    _SP.Logger.LogWarn("Invalid ActivityTask style folder for ActivityID=%s: %s", tostring(ActivityID), tostring(FolderName))
    return
  end
  local SubModuleConfig = self.DataSystem.SubModuleConfig
  local ActivityTaskStyleMappings = SubModuleConfig and SubModuleConfig.ActivityTaskStyleMappings
  if not ActivityTaskStyleMappings or 0 == #ActivityTaskStyleMappings then
    _SP.Logger.LogWarn("ActivityTask style mappings are unavailable")
    return
  end
  for _, Mapping in ipairs(ActivityTaskStyleMappings) do
    local TextureName = Mapping.TextureName
    local AssetPath = string.format("%s%s/%s.%s", ActivityTaskStyleBasePath, FolderName, TextureName, TextureName)
    self.IconLoader:LoadIcon(AssetPath, self, self.OnActivityTaskStyleTextureLoaded, Mapping.WidgetNames, ActivityID, LoadGeneration, TextureName)
  end
end

function c_UMG_Activity_Task_Main:OnActivityTaskStyleTextureLoaded(TextureAsset, WidgetNames, ActivityID, LoadGeneration, TextureName)
  if not (self.bActivityTaskStyleAlive and self.ActivityTaskStyleActivityID == ActivityID and self.ActivityTaskStyleLoadGeneration == LoadGeneration and self.DataSystem) or self.DataSystem:GetActivityID() ~= ActivityID then
    return
  end
  if not TextureAsset then
    _SP.Logger.LogWarn("ActivityTask style texture is unavailable: %s (ActivityID=%s)", tostring(TextureName), tostring(ActivityID))
    return
  end
  for _, WidgetName in ipairs(WidgetNames or {}) do
    local ImageWidget = self.WidgetBP and self.WidgetBP[WidgetName]
    if ImageWidget then
      ImageWidget:SetBrushFromTexture(TextureAsset, false)
    end
  end
end

function c_UMG_Activity_Task_Main:OnShow()
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Common_Title)
  local ActivitySubModule = self.DataSystem:GetOtherSubModule("Activity")
  if nil ~= ActivitySubModule then
    ActivitySubModule:OnOtherActivitySubSystemActive(0, self)
  end
  self:UpdataActivityDate()
  self:UpdataPreviewItem()
end

function c_UMG_Activity_Task_Main:_RefreshTitleContent()
  if not (self.bIsShow == true and self.TitleController) or not self.ActivityTaskSystem then
    return
  end
  local NextResetTime
  local ActivityID = self.DataSystem:GetActivityID()
  if not self.ActivityTaskSystem:IsLastActivityTaskReset(ActivityID) then
    NextResetTime = self.ActivityTaskSystem:GetNextActivityTaskResetTime(ActivityID)
  end
  local ActivityInfo = self.ActivityTaskSystem:GetCurrentActivityData()
  local ActivityData = ActivityInfo and ActivityInfo.ActivityData
  local Title = ActivityData and ActivityData.Name or 0
  local Desc = ActivityData and ActivityData.Desc or 0
  local StartTime = ActivityData and ActivityData.StartTime or 0
  local EndTime = ActivityData and ActivityData.EndTime or 0
  self.TitleController:SetContent(Title, Desc, StartTime, EndTime, true, NextResetTime)
end

function c_UMG_Activity_Task_Main:OnHidden()
  self.ActivityTaskStyleActivityID = nil
  self.ActivityTaskStyleLoadGeneration = (self.ActivityTaskStyleLoadGeneration or 0) + 1
end

function c_UMG_Activity_Task_Main:OnTaskInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local TaskData = self.TaskData[TableIndex]
  if not self.TaskChildCtrls[TableIndex] then
    local Controller = ActivityTaskController.New(self)
    self.TaskChildCtrls[TableIndex] = Controller
    self.TaskChildCtrls[TableIndex]:LoadWidget(Widget)
  end
  self.TaskChildCtrls[TableIndex]:SetTaskData(TaskData)
end

function c_UMG_Activity_Task_Main:OnTaskReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local ChildCtrl = self.TaskChildCtrls[TableIndex]
  if ChildCtrl then
    ChildCtrl:UnLoadWidget()
    self.TaskChildCtrls[TableIndex] = nil
  end
end

function c_UMG_Activity_Task_Main:UpdataActivityDate()
  self:UpdateActivityTaskStyle()
  self.TaskData = self.DataSystem:GetTaskInfo()
  self:_RefreshTitleContent()
  local Len = self.DataSystem:GetTaskLenght()
  self.WidgetBP.List_Task:BP_ResetItems(Len)
end

function c_UMG_Activity_Task_Main:UpdataPreviewItem()
  local ItemID = self.DataSystem:GetPreviewItemIDByActivityID()
  if ItemID then
    local ItemData = self.DataSystem:GetItemDataByID(ItemID)
    if not ItemData then
      return
    end
    self:SetWidgetLuaBindingLocalizedText("NameBoard_Txt_Type_Text", ItemData.TypeDesc)
    if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
      self:SetWidgetLuaBindingValue("NameBoard_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("NameBoard_HorizontalBox_Char_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      local CharId = ItemData.Param and ItemData.Param[1]
      if not CharId then
        return
      end
      local C_CharacterClientTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharId)
      local P_CharacterTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharId)
      if C_CharacterClientTableInfo then
        self:SetWidgetLuaBindingLocalizedText("NameBoard_Txt_Name_Text", C_CharacterClientTableInfo.Name)
      end
      if P_CharacterTableInfo then
        local C_IdentityTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, P_CharacterTableInfo.Identity_Type)
        if C_IdentityTableInfo then
          self:SetWidgetLuaBindingLocalizedText("NameBoard_Txt_Identity_Text", C_IdentityTableInfo.RichName)
          if C_IdentityTableInfo.IconPath then
            self.IconLoader:LoadIcon(C_IdentityTableInfo.IconPath, self, self.OnLoadedPreCharIcon, "Img_Icon")
          end
        end
        local eleType = tonumber(P_CharacterTableInfo.Element_Type)
        local elementIconInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, eleType)
        if elementIconInfo and elementIconInfo.ElementIconGradientColor then
          self.IconLoader:LoadIcon(elementIconInfo.ElementIconGradientColor, self, self.OnLoadedPreCharIcon, "Img_ElementIcon")
        end
        local star = P_CharacterTableInfo.Rare_Type or 0
        self.WidgetBP.NameBoard.List_Level:BP_SetListItems(star)
      end
    elseif ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
      self:SetWidgetLuaBindingValue("NameBoard_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("NameBoard_HorizontalBox_Char_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingLocalizedText("NameBoard_Txt_Name_Text", ItemData.Name)
    else
      self:SetWidgetLuaBindingValue("NameBoard_Visibility", UE.ESlateVisibility.Collapsed)
    end
  else
    self:SetWidgetLuaBindingValue("NameBoard_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Activity_Task_Main:OnLoadedPreCharIcon(TextureAsset, IconName)
  if not TextureAsset then
    return
  end
  if IconName then
    self.WidgetBP.NameBoard[IconName]:SetBrushFromTexture(TextureAsset)
  end
end

function c_UMG_Activity_Task_Main:BindEvent_NameBoard_Btn_Preview_ButtonClickedEvent()
  if self.DataSystem then
    self.DataSystem:TrackDataReport_Activity_ActivityClickTask({
      button_name = self.DataSystem.SubModuleConfig.TrackButtonName.RewardPreview
    })
  end
  local ItemID = self.DataSystem:GetPreviewItemIDByActivityID()
  if not ItemID then
    return
  end
  local ItemData = self.DataSystem:GetItemDataByID(ItemID)
  if not ItemData then
    return
  end
  if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    if not ItemData.Param then
      return
    end
    if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
      self.SwitcherHandle = self.DataSystem:PreviewCharacter(ItemData.Param[1] or 0)
    end
    return
  end
  local ItemListIdsV = {ItemID}
  local args = {ItemListIds = ItemListIdsV, CurClickIndex = 1}
  if self.PopupSystem then
    self.PopupSystem:OnShowPropsTips(args, "UMG_Activity_Task_Main")
  end
end

return c_UMG_Activity_Task_Main
