function rx_bits = receive_signal_zf_sic_column_no_order(y, H, M, Nt)
    % receive_signal_zf_sic_column_order: H 행렬의 열벡터 순서대로 SIC 수행
    % y: 수신 신호, H: 채널 행렬, M: 변조 차수, Nt: 송신 안테나 수

    k = log2(M);
    rx_bits = zeros(Nt, k);
    
    current_y = y; % 간섭이 제거될 수신 신호 (업데이트됨)
    
    % H 행렬의 열벡터 순서대로 (1열부터 Nt열까지) 루프 수행
    for j = 1:Nt
        % 1. 현재 남은 채널 성분들에 대한 ZF 가중치 계산
        % j번째 열부터 마지막 열까지의 성분들만 고려함
        % (이전 열들의 성분은 이미 current_y에서 제거되었다고 가정)
        H_remaining = H(:, j:Nt);
        W_zf = inv(H_remaining'*H_remaining)*H_remaining';
        
        % 2. 현재 처리 중인 열(H의 j번째 열)에 해당하는 신호 검출
        % H_remaining의 첫 번째 열이 원본 H의 j번째 열이므로 W_zf의 첫 번째 행 사용
        w = W_zf(1, :);
        x_hat_soft = w * current_y;
        
        % 3. 복조 (Slicing) 및 비트 저장
        if M == 4 % QPSK
            b2 = real(x_hat_soft) < 0; 
            b1 = imag(x_hat_soft) < 0;
            rx_bits(j, :) = [b1, b2];
            % 간섭 제거(Cancellation)를 위해 심볼 재구성
            x_reconstructed = (1/sqrt(2)) * ((1-2*b2) + 1j*(1-2*b1));
            
        elseif M == 16 % 16-QAM
            temp_x = x_hat_soft * sqrt(10);
            re = real(temp_x); im = imag(temp_x);
            b3 = re > 0; b4 = abs(re) < 2;
            b1 = im > 0; b2 = abs(im) < 2;
            rx_bits(j, :) = [b1, b2, b3, b4];
            % 간섭 제거(Cancellation)를 위해 심볼 재구성
            re_val = (2*b3-1) * (3-2*b4);
            im_val = (2*b1-1) * (3-2*b2);
            x_reconstructed = (1/sqrt(10)) * (re_val + 1j*im_val);
        end
        
        % 4. Successive Interference Cancellation (SIC)
        % 수신 신호 current_y에서 방금 검출한 j번째 열벡터 성분(H(:, j) * x)을 제거
        current_y = current_y - H(:, j) * x_reconstructed;
    end
end