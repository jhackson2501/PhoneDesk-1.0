# PhoneDesk (reimplemented) — Windows

Versão reimplementada do PhoneDesk usando scrcpy + sndcpy (opcional) e uma UI em PowerShell WinForms.

Requisitos mínimos
- Windows 10/11 (x64)
- PowerShell 5.1 (Windows integrado) ou PowerShell 7+
- Java (se quiser usar sndcpy) — recomendado JRE 8+
- VLC (opcional) para reprodução de áudio do sndcpy
- USB debugging ativado no Android

Como instalar (rápido)
1. Execute `app\Install-Tools.ps1` (executar como Administrador) ou use o botão "Instalar Ferramentas" na UI.
   - Isso tentará baixar platform-tools (adb), scrcpy e sndcpy nas pastas tools\platform-tools, tools\scrcpy e tools\sndcpy.
2. Conecte o dispositivo por USB e autorize a depuração.
3. Execute `PhoneDesk_Portable.cmd` e use os botões:
   - "Iniciar Espelhamento (1080p)" para scrcpy normal
   - "Iniciar DeX (Compacto)" para tentar usar virtual display mode
   - "Iniciar Audio" para ativar forwarding de áudio (sndcpy/scrcpy fallback)
   - "Parar" para fechar scrcpy
   - "Abrir Log" para ver phone_desk.log

Observações sobre áudio
- sndcpy é geralmente a melhor opção para encaminhar áudio do Android para o PC; requer Java e um player (VLC recomendado).
- O script tenta baixar sndcpy automaticamente, mas se falhar você pode baixar manualmente de: https://github.com/rom1v/sndcpy
- Alguns builds do scrcpy (mais recentes) incluem suporte nativo a áudio (verifique `scrcpy --help`).

Licença e redistribuição
- scrcpy: Apache-2.0 (ok para redistribuir, leia a licença)
- sndcpy e outras ferramentas são de terceiros — verifique licenças nos projetos originais antes de redistribuir binários.
