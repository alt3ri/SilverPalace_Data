local c_UMG_SkinMysteryBox_StingerFrame_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_StingerFrame_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MoviePlayerPanel_Quality_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_SSR_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_StingerFrame_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_StingerFrame_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_StingerFrame_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_StingerFrame_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_StingerFrame_Base:OnShow Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_StingerFrame_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_StingerFrame_Base:OnHidden Please override this function on Controller")
end

return c_UMG_SkinMysteryBox_StingerFrame_Base
