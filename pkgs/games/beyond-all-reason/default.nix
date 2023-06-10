{ appimageTools, lib, fetchurl }:
let
  name = "beyond-all-reason";
  version = "1.2124.0";
in appimageTools.wrapType2 {
  inherit name;
  src = fetchurl {
    url = "https://github.com/beyond-all-reason/BYAR-Chobby/releases/download/v${version}/Beyond-All-Reason-${version}.AppImage";
    hash = "sha256-3g0D2xG7lLn5jAu4q3KsWethnzbCsic5Z3nC/CX4w88=";
  };
  extraPkgs = pkgs: with pkgs; [ openal ];

  meta = with lib; {
    description = "A next-gen Total Annihilation derivative";
    homepage = "https://www.beyondallreason.info";
    license = with licenses; [ gpl3 ];
    maintainers = with maintainers; [ tgunnoe ];
    platforms = [ "x86_64-linux" ];
  };
}
