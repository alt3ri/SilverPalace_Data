local c_UMG_BigMonthCard_LevelUp_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_LevelUp_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_BigBoy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BigGirl_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_SmallGirl_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_SmallBoy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LevelUp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LevelUpNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_LevelUp_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_LevelUp_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_LevelUp_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_LevelUp_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_LevelUp_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_LevelUp_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_LevelUp_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BigMonthCard_LevelUp_Base
