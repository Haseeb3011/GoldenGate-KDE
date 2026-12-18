workspace.windowList().forEach(function(w){
  if(w.resourceClass=="org.kde.dolphin"||w.resourceClass=="dolphin"){ w.frameGeometry={x:90,y:110,width:900,height:580}; }
  if(w.resourceClass=="systemsettings"||w.resourceClass=="org.kde.systemsettings"){ w.frameGeometry={x:560,y:190,width:960,height:640}; }
  if(w.resourceClass=="org.kde.dolphin"||w.resourceClass=="dolphin"){ workspace.activeWindow=w; }
});
