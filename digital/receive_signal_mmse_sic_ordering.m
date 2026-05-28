function rx_bits = receive_signal_mmse_sic_ordering(y, H, M, Nt, SNR)
    % receive_signal_mmse_sic_ordering: H 열벡터 크기 기반 Ordering 적용 MMSE-SIC
    % y: 수신 신호, H: 채널 행렬, M: 변조 차수, Nt: 송신 안테나 수, noise_var: 노이즈 분산
    
    k = log2(M);
    rx_bits = zeros(Nt, k);
    
    current_y = y;
    current_H = H;
    
    % H 행렬의 열이 삭제될 때 원래 안테나 번호를 기억하기 위한 추적 배열
    remaining_indices = 1:Nt; 
    
    for i = 1:Nt
        % --- 1. MMSE 가중치 행렬 계산 ---
        W_zf = inv(current_H'*current_H + eye(Nt+1-i)/SNR)*current_H';
        
        % --- 2. Ordering (가장 신호 품질이 좋은 안테나 찾기) ---
        % MMSE에서는 W_zf의 각 행 벡터의 크기(norm)가 작을수록 노이즈 증폭이 적음
        % sum(..., 2)는 각 행에 대해 열 방향으로 더하라는 의미입니다.
        row_norms = sum(abs(W_zf).^2, 2); 
        
        % 노이즈 증폭이 가장 적은(값이 가장 작은) 행의 인덱스(best_idx) 찾기
        [~, best_idx] = min(row_norms);
        
        % 이 열이 원래 몇 번째 안테나에서 온 신호인지 매핑
        target_ant_idx = remaining_indices(best_idx);
        
        % --- 3. MMSE Detection ---
        w = W_zf(best_idx, :); 
        x_hat_soft = w * current_y;
        
        % --- 4. Slicing (Hard Decision) ---
        if M == 4 % QPSK
            b2 = real(x_hat_soft) < 0; 
            b1 = imag(x_hat_soft) < 0;
            rx_bits(target_ant_idx, :) = [b1, b2]; % 원래 안테나 위치에 저장
            
            % 간섭 제거를 위해 다시 심볼화
            x_reconstructed = (1/sqrt(2)) * ((1-2*b2) + 1j*(1-2*b1));
            
        elseif M == 16 % 16-QAM
            temp_x = x_hat_soft * sqrt(10);
            re = real(temp_x); im = imag(temp_x);
            b3 = re > 0; b4 = abs(re) < 2;
            b1 = im > 0; b2 = abs(im) < 2;
            rx_bits(target_ant_idx, :) = [b1, b2, b3, b4]; % 원래 안테나 위치에 저장
            
            % 간섭 제거를 위해 다시 심볼화
            re_val = (2*b3-1) * (3-2*b4);
            im_val = (2*b1-1) * (3-2*b2);
            x_reconstructed = (1/sqrt(10)) * (re_val + 1j*im_val);
        end
        
        % --- 5. Interference Cancellation (간섭 제거) ---
        % 수신 신호에서 방금 검출한 '가장 품질이 좋은 신호'의 성분을 제거
        current_y = current_y - current_H(:, best_idx) * x_reconstructed;
        
        % --- 6. Deflation (채널 행렬 및 인덱스 업데이트) ---
        % 이미 처리한 열을 채널 행렬에서 삭제
        current_H(:, best_idx) = [];
        % 추적 중인 인덱스 배열에서도 해당 안테나 번호를 삭제
        remaining_indices(best_idx) = []; 
    end
end