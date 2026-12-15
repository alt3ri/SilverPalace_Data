local c_UMG_BulletinBoard_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BulletinBoard_Main_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_BulletinBoard_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BulletinBoard_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BulletinBoard_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BulletinBoard_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BulletinBoard_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_BulletinBoard_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BulletinBoard_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BulletinBoard_Main_Base:Button_Quit_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_BulletinBoard_Main_Base:Button_Quit_OnButtonClicked Please override this function on Controller")
end

function c_UMG_BulletinBoard_Main_Base:Exit_Anim_OnAnimationEnd()
  _SP.Logger.LogWarn("c_UMG_BulletinBoard_Main_Base:Exit_Anim_OnAnimationEnd Please override this function on Controller")
end

return c_UMG_BulletinBoard_Main_Base
