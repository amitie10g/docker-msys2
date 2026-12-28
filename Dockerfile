ARG VERSION=ltsc2022
FROM mcr.microsoft.com/windows/servercore:$VERSION

RUN powershell -Command "[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12; \
    $uri = $(Invoke-RestMethod -UseBasicParsing https://api.github.com/repos/msys2/msys2-installer/releases/latest | \
            Select -ExpandProperty 'assets' | \
            Select -ExpandProperty 'browser_download_url' | \
            Select-String -Pattern '.sfx.exe$').ToString(); \
    Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile C:\\windows\\temp\\msys2-base.exe" && \
    C:\\windows\\temp\\msys2-base.exe -y -oC:\\ && \
    del "C:\windows\temp\msys2-base.exe" && \
    setx /M PATH "%PATH%;C:\msys64\usr\local\bin;C:\msys64\usr\bin;C:\msys64\bin"

RUN bash -l -c "pacman-key --init && pacman-key --populate msys2" && \
    bash -l -c "pacman -Syuu --needed --noconfirm --noprogressbar" && \
    bash -l -c "pacman -Syu --needed --noconfirm --noprogressbar" && \
    bash -l -c "gpgconf --kill all && pacman -Scc --noconfirm && rm -rf /var/cache/pacman/pkg/*"

WORKDIR C:\\Users\\ContainerAdministrator
CMD ["bash", "-l"]
