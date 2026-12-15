local c_UMG_Dungeon_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Victory_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Stage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Stage_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Dungeon_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Dungeon_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Dungeon_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Dungeon_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Main_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Dungeon_Main_Base
