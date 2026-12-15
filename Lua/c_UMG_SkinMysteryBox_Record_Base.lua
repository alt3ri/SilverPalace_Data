local c_UMG_SkinMysteryBox_Record_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_Record_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Title_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Record_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Record_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Record_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Record_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Record_Base:OnShow Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Record_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Record_Base:OnHidden Please override this function on Controller")
end

return c_UMG_SkinMysteryBox_Record_Base
