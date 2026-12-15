local c_UMG_BattleTutorialInfo_EnemyInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleTutorialInfo_EnemyInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Icon_Element_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Icon_Element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_EnemyInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_EnemyInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_EnemyInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_EnemyInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_EnemyInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_EnemyInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_EnemyInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_EnemyInfo_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_EnemyInfo_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized Please override this function on Controller")
end

return c_UMG_BattleTutorialInfo_EnemyInfo_Base
