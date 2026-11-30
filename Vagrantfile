# ITI-922 Seguridad de TI II — Proyecto 2: caja negra para pentesting.
#
#   vagrant up        levanta la máquina (la primera vez descarga la caja, ~2-3 GB)
#   vagrant halt      la apaga
#   vagrant destroy   la elimina; un nuevo `vagrant up` la deja como nueva
#
# La máquina NO permite `vagrant ssh`: es una caja negra. Las aplicaciones se
# acceden desde el navegador en https://<app>.iti922.tusandbox.com
# Vagrant incluye el comunicador "none" (sin SSH) detrás de una bandera
# experimental; aquí se registra directamente para que `vagrant up` no espere SSH.
unless defined?(ITI922NoneCommunicator)
  require Vagrant.source_root.join("plugins/communicators/none/communicator").to_s
  class ITI922NoneCommunicator < Vagrant.plugin("2")
    name "iti922 none communicator"
    communicator("none") { VagrantPlugins::CommunicatorNone::Communicator }
  end
end

Vagrant.configure("2") do |config|
  config.vm.communicator = "none"
  config.vm.box     = "iti922/cajanegra"
  config.vm.box_url = "https://drive.usercontent.google.com/download?id=1s7o0-1Pztq-93RwvvDVSceI9qXZ8-nuw&export=download&confirm=t"
  config.vm.box_download_checksum      = "ff5814d25eb85541e155502fd08379714a2f13c12290f80676af9378252a64be"
  config.vm.box_download_checksum_type = "sha256"

  # IP fija de la red host-only; el DNS de *.iti922.tusandbox.com apunta aquí.
  config.vm.network "private_network", ip: "192.168.56.80"

  config.vm.provider "virtualbox" do |vb|
    vb.name   = "iti922-cajanegra"
    vb.memory = 4096   # mínimo recomendado: 3072
    vb.cpus   = 2
  end
end
