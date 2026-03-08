function objects = all()
    objects.QPSKA = Modulation.QPSK([1, 1j, -1j, -1]);
    objects.QPSKB = Modulation.QPSK();
    objects.QPSK_Err = Modulation.QPSK( [exp(1j * pi / 4), exp(3j * pi / 4), exp(-3j * pi / 4), exp(-1j * pi / 4)]);
    objects.QAM16 = Modulation.QAM16();
end